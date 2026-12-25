"""python3 tests/upload_test.py : runs tools/launch/upload.py against a small pretend Roblox on this computer."""
import contextlib, email.parser, email.policy, http.server, io, json, os, re, shutil, subprocess, sys, tempfile, threading, unittest, urllib.parse

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'launch'))
sys.dont_write_bytecode = True
import upload

PATHS = {
    'passes': (r'/game-passes/v1/universes/77/game-passes', 'gamePasses', 'gamePassId'),
    'products': (r'/developer-products/v2/universes/77/developer-products', 'developerProducts', 'productId'),
}


class Pretend(http.server.BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass

    def answer(self, code, data=None, headers=()):
        body = json.dumps(data if data is not None else {}).encode()
        self.send_response(code)
        for k, v in headers:
            self.send_header(k, v)
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def form(self):
        body = self.rfile.read(int(self.headers.get('Content-Length') or 0))
        kind = self.headers.get('Content-Type') or ''
        if kind.startswith('multipart/'):
            message = email.parser.BytesParser(policy=email.policy.HTTP).parsebytes(f'Content-Type: {kind}\r\n\r\n'.encode() + body)
            return {p.get_param('name', header='content-disposition'): p.get_payload(decode=True) if p.get_filename() else p.get_content() if p.get_content_type() == 'text/plain' else json.loads(p.get_payload(decode=True)) for p in message.iter_parts()}
        return json.loads(body) if kind == 'application/json' else body

    def do(self):
        w, url = self.server.world, urllib.parse.urlparse(self.path)
        q, path, m = dict(urllib.parse.parse_qsl(url.query)), url.path, self.command
        form = self.form() if m != 'GET' else None
        if m != 'GET':
            w['writes'].append((m, path, q, form))
        if self.headers.get('x-api-key') != 'secret':
            return self.answer(401, {'message': 'no'})
        if w['busy'] > 0:
            w['busy'] -= 1
            return self.answer(429, {}, [('Retry-After', '1')])
        if path == '/cloud/v2/universes/77':
            return self.answer(200, {'displayName': 'Test', 'rootPlace': 'universes/77/places/88', **w['owner']})
        for kind, (base, listed, number) in PATHS.items():
            if path == base + '/creator':
                if kind in w['blind']:
                    return self.answer(500)
                rows, at = list(w[kind].items()), int(q.get('pageToken') or 0)
                size = 20  # smaller than asked for, so every page has to be read
                return self.answer(200, {listed: [{'name': n, number: i['id']} for n, i in rows[at:at + size]], 'nextPageToken': str(at + size) if at + size < len(rows) else ''})
            if path == base and m == 'POST':
                assert form['name'] not in w[kind], 'made twice: ' + form['name']
                assert form['imageFile'][:3] == b'\xff\xd8\xff' or form['imageFile'][:4] == b'\x89PNG'
                assert form['isForSale'].strip() == 'true' and int(form['price']) > 0
                w['next'] += 1
                w[kind][form['name']] = {'id': w['next'], 'price': int(form['price'])}
                if form['name'] in w['late']:
                    return self.answer(502)  # made, but the answer gets lost
                return self.answer(200, {number: w['next'], 'name': form['name']})
            if path.startswith(base + '/') and m == 'PATCH':
                w[kind][form['name']]['price'] = int(form['price'])
                return self.answer(204)
        if path == '/v1/universes/77/badges':
            return self.answer(200, {'data': [{'name': n, 'id': i} for n, i in w['badges'].items()], 'nextPageCursor': None})
        if path == '/legacy-badges/v1/universes/77/badges':
            assert form['expectedCost'].strip() == '0', 'a badge may never cost anything'
            if w['free'] == 0:
                return self.answer(400, {'errors': [{'code': 18, 'message': 'Expected badge cost is different'}]})
            w['free'] -= 1
            w['next'] += 1
            w['badges'][form['name']] = w['next']
            return self.answer(200, {'id': w['next']})
        if path == '/assets/v1/assets' and m == 'POST':
            assert form['request']['creationContext'] == {'creator': {'userId': '5'}, 'assetPrivacy': 'OpenUse'} and form['fileContent']
            w['images'] += 1
            return self.answer(200, {'path': f'operations/op{w["images"]}', 'operationId': f'op{w["images"]}', 'done': False})
        if path.startswith('/assets/v1/operations/op'):
            return self.answer(200, {'done': True, 'response': {'assetId': str(900 + int(path.rsplit('op', 1)[1]))}})
        if path == '/assets/v1/assets/88' and m == 'PATCH':
            w['page'][q['updateMask']] = form['request']
            return self.answer(200)
        if path == '/cloud/v2/universes/77/places/88' and m == 'PATCH':
            w['page']['text'] = form
            return self.answer(200)
        home = '/thumbnail-personalization-api/v1/universes/77'
        if path == home + '/thumbnails/uploads':
            w['homes'] += 1
            return self.answer(200, {'fileToOperationIdDict': {'picture.jpg': f'h{w["homes"]}'}})
        if path == home + '/thumbnails/uploads/status':
            return self.answer(200, {'uploadThumbnailStatusDict': {q['operationIds']: {'homepageThumbnailId': 'T' + q['operationIds']}}})
        if path == home + '/personalization/create':
            w['page']['home'] = form
            return self.answer(200)
        if path == '/universes/v1/77/places/88/versions':
            w['page']['place'] = (q['versionType'], form[:8])
            return self.answer(200, {'versionNumber': 3})
        self.answer(404, {'message': path})

    do_GET = do_POST = do_PATCH = do


class Test(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.ids = os.path.join(self.dir, 'Ids.luau')
        text = upload.read('src/shared/Ids.luau')
        for group in upload.Ids.GROUPS:
            text = re.sub(group + r' = \{.*?\}', group + ' = {}', text, count=1, flags=re.S)
        with open(self.ids, 'w', encoding='utf8') as f:
            f.write(text)
        self.server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Pretend)
        self.server.world = self.w = {'passes': {}, 'products': {}, 'badges': {}, 'writes': [], 'busy': 0, 'blind': set(), 'late': set(), 'free': 5, 'next': 100, 'images': 0, 'homes': 0, 'page': {}, 'owner': {'user': 'users/5'}}
        threading.Thread(target=self.server.serve_forever, daemon=True).start()

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        shutil.rmtree(self.dir)

    def run_it(self, go=True, parts=upload.PARTS, update=False, key='secret'):
        base = f'http://127.0.0.1:{self.server.server_port}'
        self.said = []
        launch = upload.Launch(upload.Roblox(key, base, base, 0, lambda _: None), 77, go, update, self.said.append, self.ids, os.path.join(self.dir, 'state.json'))
        return launch.run(parts), launch

    def test_looking_changes_nothing(self):
        before = upload.read(self.ids)
        ok, launch = self.run_it(go=False, parts=[*upload.PARTS, 'place'])
        self.assertTrue(ok)
        self.assertEqual(self.w['writes'], [])
        self.assertEqual(upload.read(self.ids), before)
        self.assertEqual(launch.missing, 18 + 47 + 42 + 15 + 1 + 1)

    def test_everything_and_again(self):
        self.w['busy'], self.w['late'] = 3, {'Lucky Clover', 'Server Luck', 'Gift VIP'}
        ok, launch = self.run_it()
        self.assertTrue(ok, '\n'.join(self.said))
        self.assertEqual((len(self.w['passes']), len(self.w['products']), len(self.w['badges'])), (18, 47 + 42, 5))
        self.assertEqual(list(self.w['badges'])[0], 'Welcome to Starfall Isles')
        ids = upload.Ids(self.ids).all
        self.assertEqual([len(ids[g]) for g in upload.Ids.GROUPS], [18, 47, 42, 5])
        self.assertEqual(ids['passes']['vip'], self.w['passes']['VIP']['id'])
        self.assertEqual(ids['gifts']['vip'], self.w['products']['Gift VIP']['id'])
        self.assertEqual(self.w['page']['text']['serverSize'], 12)
        self.assertLessEqual(len(self.w['page']['text']['description']), 1000)
        self.assertEqual(self.w['page']['icon'], {'assetId': '88', 'icon': 'assets/901'})
        self.assertEqual(len(self.w['page']['previews']['previews']), 6)
        self.assertEqual(self.w['page']['home']['homepageThumbnailIds'], ['Th1', 'Th2', 'Th3', 'Th4', 'Th5'])
        # the next day: only the badges are left, no picture is sent twice
        self.w['free'], self.w['writes'] = 5, []
        self.assertTrue(self.run_it()[0])
        self.assertEqual(len(self.w['badges']), 10)
        self.assertEqual([p for m, p, *_ in self.w['writes'] if m == 'POST' and 'badges' not in p], [])
        # and the file still works in the game
        test = os.path.join(self.dir, 'look.luau')
        with open(test, 'w') as f:
            f.write(f'local i = require("./Ids")\nassert(i.passes.vip == {ids["passes"]["vip"]} and i.gifts.vip and i.badges.welcome and i.club == "")\n')
        lune = shutil.which('lune') or shutil.which('lune', path=os.path.expanduser('~/.cargo/bin'))
        if lune:
            subprocess.run([lune, 'run', test], check=True)

    def test_lost_ids_are_found_again(self):
        self.run_it(parts=['passes'])
        ids = upload.Ids(self.ids)
        ids.all['passes'].clear()
        ids.set('products', 'gems1', 4)
        self.w['writes'] = []
        self.run_it(parts=['passes'])
        self.assertEqual(self.w['writes'], [])
        self.assertEqual(len(upload.Ids(self.ids).all['passes']), 18)

    def test_update(self):
        self.run_it(parts=['passes'])
        self.w['passes']['VIP']['price'] = 1
        self.assertTrue(self.run_it(parts=['passes'], update=True)[0])
        self.assertEqual(self.w['passes']['VIP']['price'], next(i['price'] for i in json.loads(upload.read('tools/launch/items.json'))['passes'] if i['key'] == 'vip'))

    def test_never_makes_things_blindly(self):
        self.w['blind'] = {'passes'}
        ok, _ = self.run_it(parts=['passes'])
        self.assertFalse(ok)
        self.assertEqual(self.w['writes'], [])

    def test_groups_pay_for_badges_so_they_are_left_out(self):
        self.w['owner'] = {'group': 'groups/9'}
        self.run_it(parts=['badges'])
        self.assertEqual(self.w['writes'], [])

    def test_wrong_key(self):
        with self.assertRaises(upload.Problem):
            self.run_it(key='other')
        self.assertEqual(self.w['writes'], [])


if __name__ == '__main__':
    unittest.main()
