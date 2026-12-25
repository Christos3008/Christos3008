#!/usr/bin/env python3
"""Makes everything Starfall Isles needs on Roblox: passes, products, gifts and badges with their pictures, the game's icon, thumbnails and text.

    python3 tools/launch/upload.py --universe 123456789                 shows what is missing, changes nothing
    python3 tools/launch/upload.py --universe 123456789 --go            makes what is missing
    python3 tools/launch/upload.py --universe 123456789 --go --only passes,badges
    python3 tools/launch/upload.py --universe 123456789 --go --update   also brings names, texts, prices and pictures up to date
    python3 tools/launch/upload.py --universe 123456789 --go --only place     builds the game with the new ids and publishes it

The API key is read from the environment variable ROBLOX_API_KEY and is only ever sent to Roblox. It needs nothing but Python 3.
Running it twice is safe: what already exists is found by its name and used again. Badges are only made while they are free (five a day).
"""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, uuid
import urllib.error, urllib.parse, urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PARTS = ('passes', 'products', 'gifts', 'badges', 'page')
API, BADGES = 'https://apis.roblox.com', 'https://badges.roblox.com'
SCOPES = ('game-pass:{u}:read,write', 'developer-product:{u}:read,write', 'legacy-universe.badge:{u}:manage-and-spend-robux', 'badge:{u}:read',
          'asset::read,write', 'universe.place:{u}:write', 'universe.thumbnail:{u}:read,write', 'universe-places:{u}:write')


def read(path, how='r'):
    with open(os.path.join(ROOT, path), how, encoding=None if 'b' in how else 'utf8') as f:
        return f.read()


class Problem(Exception):
    def __init__(self, status, text):
        super().__init__(f'Roblox answered {status}: {text}')
        self.status, self.text = status, text


class Roblox:
    def __init__(self, key, api=API, badges=BADGES, pause=0.4, wait=time.sleep):
        self.key, self.api, self.badges, self.pause, self.wait = key, api, badges, pause, wait

    def send(self, method, path, fields=None, files=None, data=None, kind=None, query=None, base=None):
        """One request. Too many requests and short failures are tried again, but something that makes a new thing is not: the caller looks first."""
        url = (base or self.api) + path + ('?' + urllib.parse.urlencode(query) if query else '')
        headers = {'x-api-key': self.key, 'User-Agent': 'starfall-launch'}
        if fields is not None or files:
            line = uuid.uuid4().hex
            body = b''
            for name, value in (fields or {}).items():
                typed = isinstance(value, (dict, list))
                value = json.dumps(value) if typed else str(value).lower() if isinstance(value, bool) else str(value)
                body += (f'--{line}\r\nContent-Disposition: form-data; name="{name}"\r\n' + ('Content-Type: application/json\r\n' if typed else '') + f'\r\n{value}\r\n').encode()
            for name, file in (files or {}).items():
                ending = file.rsplit('.', 1)[-1].lower()
                body += (f'--{line}\r\nContent-Disposition: form-data; name="{name}"; filename="picture.{ending}"\r\nContent-Type: image/{"jpeg" if ending == "jpg" else ending}\r\n\r\n').encode()
                body += read(file, 'rb') + b'\r\n'
            data, kind = body + f'--{line}--\r\n'.encode(), f'multipart/form-data; boundary={line}'
        elif isinstance(data, (dict, list)):
            data, kind = json.dumps(data).encode(), 'application/json'
        if kind:
            headers['Content-Type'] = kind
        for attempt in range(6):
            self.wait(self.pause)
            try:
                with urllib.request.urlopen(urllib.request.Request(url, data=data, method=method, headers=headers), timeout=120) as answer:
                    text = answer.read().decode()
                    return json.loads(text) if text else {}
            except urllib.error.HTTPError as e:
                text = e.read().decode(errors='replace')[:400]
                if e.code == 429 or (e.code >= 500 and method != 'POST'):
                    if attempt < 5:
                        self.wait(min(60, float(e.headers.get('Retry-After') or 2 ** (attempt + 1))))
                        continue
                raise Problem(e.code, text) from None
            except (urllib.error.URLError, TimeoutError, ConnectionError) as e:
                if method == 'POST' or attempt == 5:
                    raise Problem(0, f'no answer ({getattr(e, "reason", e)})') from None
                self.wait(2 ** (attempt + 1))

    def pages(self, path, items, token='pageToken', next_='nextPageToken', query=None, base=None):
        found, at = [], None
        while True:
            answer = self.send('GET', path, query={**(query or {}), **({token: at} if at else {})}, base=base)
            found += answer.get(items) or []
            at = answer.get(next_)
            if not at:
                return found


class Ids:
    """src/shared/Ids.luau, saved after every single thing, so a stopped run goes on where it was."""
    GROUPS = ('passes', 'products', 'gifts', 'badges')

    def __init__(self, path):
        self.path, text = path, read(path)
        at = text.index('return {')
        self.head, text = text[:at], text[at:]  # the comment on top has an example that must not be read
        self.all = {}
        for group in self.GROUPS:
            block = re.search(group + r' = \{(.*?)\}', text, re.S).group(1)
            self.all[group] = {k: int(v) for k, v in re.findall(r'(\w+) = (\d+)', block)}
        self.club = re.search(r'club = "([^"]*)"', text).group(1)

    def text(self):
        out = [self.head + 'return {']
        for group in self.GROUPS:
            rows = [f'\t\t{key} = {value},' for key, value in self.all[group].items()]
            out += [f'\t{group} = {{', *rows, '\t},'] if rows else [f'\t{group} = {{}},']
        numbers = '{ [string]: number }'
        out += [f'\tclub = "{self.club}", -- the subscription, "EXP-..."', '} :: { ' + ', '.join(f'{g}: {numbers}' for g in self.GROUPS) + ', club: string }', '']
        return '\n'.join(out)

    def set(self, group, key, value):
        self.all[group][key] = int(value)
        with open(self.path + '.new', 'w', encoding='utf8', newline='\n') as f:
            f.write(self.text())
        os.replace(self.path + '.new', self.path)


class Launch:
    def __init__(self, roblox, universe, go=False, update=False, say=print, ids=None, state=None, items=None, page=None):
        here = os.path.join(ROOT, 'tools', 'launch')
        self.r, self.u, self.go, self.update, self.say = roblox, universe, go, update, say
        self.ids = Ids(ids or os.path.join(ROOT, 'src', 'shared', 'Ids.luau'))
        self.items = items or json.loads(read('tools/launch/items.json'))
        self.page = page or json.loads(read('tools/launch/page.json'))
        self.state_file = state or os.path.join(here, 'uploaded.json')
        self.state = json.loads(read(self.state_file)) if os.path.exists(self.state_file) else {}
        self.made = self.failed = self.missing = 0

    def passes_there(self):
        return {p['name']: p['gamePassId'] for p in self.r.pages(f'/game-passes/v1/universes/{self.u}/game-passes/creator', 'gamePasses', query={'pageSize': 50})}

    def products_there(self):
        return {p['name']: p['productId'] for p in self.r.pages(f'/developer-products/v2/universes/{self.u}/developer-products/creator', 'developerProducts', query={'pageSize': 50})}

    def badges_there(self):
        return {b['name']: b['id'] for b in self.r.pages(f'/v1/universes/{self.u}/badges', 'data', token='cursor', next_='nextPageCursor', query={'limit': 100}, base=self.r.badges)}

    def make_pass(self, item):
        return self.r.send('POST', f'/game-passes/v1/universes/{self.u}/game-passes', fields=self.sold(item), files={'imageFile': item['picture']})['gamePassId']

    def make_product(self, item):
        return self.r.send('POST', f'/developer-products/v2/universes/{self.u}/developer-products', fields=self.sold(item), files={'imageFile': item['picture']})['productId']

    def make_badge(self, item):
        fields = {'name': item['name'], 'description': item['text'], 'paymentSourceType': 1, 'expectedCost': 0, 'isActive': True, 'idempotencyKey': str(uuid.uuid4())}
        return self.r.send('POST', f'/legacy-badges/v1/universes/{self.u}/badges', fields=fields, files={'files': item['picture']})['id']

    def sold(self, item):
        return {'name': item['name'], 'description': item['text'], 'isForSale': True, 'price': item['price']}

    def group(self, group, there, make, change=None):
        wanted = self.items[group]
        try:
            known = there()
        except Problem as e:
            # without the list the same thing could be made twice, so nothing is made at all
            self.failed += 1
            return self.say(f'{group}: skipped, because the list of what exists could not be read. {e}')
        fresh = [i for i in wanted if i['name'] not in known]
        self.say(f'{group}: {len(wanted) - len(fresh)} of {len(wanted)} exist')
        for item in wanted:
            if item['name'] not in known:
                continue
            if self.go and self.ids.all[group].get(item['key']) != known[item['name']]:
                self.ids.set(group, item['key'], known[item['name']])
            if self.go and self.update and change:
                try:
                    self.r.send('PATCH', f'{change}/{known[item["name"]]}', fields=self.sold(item), files={'imageFile': item['picture']})
                    self.say(f'  updated {item["name"]}')
                except Problem as e:
                    self.failed += 1
                    self.say(f'  could not update {item["name"]}: {e}')
        for n, item in enumerate(fresh):
            cost = f' for {item["price"]} Robux' if 'price' in item else ''
            if not self.go:
                self.missing += 1
                self.say(f'  would make {item["name"]}{cost}')
                continue
            try:
                number = make(item)
            except Problem as e:
                if group == 'badges' and re.search(r'"code"\s*:\s*18\b', e.text):
                    left = len(fresh) - n
                    self.missing += left
                    return self.say(f'  today\'s free badges are used up: {left} left. Run this again tomorrow (nothing was charged).')
                number = None
                if e.status == 0 or e.status >= 500:  # it may have been made all the same
                    self.r.wait(5)
                    try:
                        number = there().get(item['name'])
                    except Problem:
                        pass
                if number is None:
                    self.failed += 1
                    self.say(f'  could not make {item["name"]}: {e}')
                    if e.status in (401, 403):
                        return self.say(f'  the key is not allowed to do this, so the other {group} are left out')
                    continue
            self.ids.set(group, item['key'], number)
            self.made += 1
            self.say(f'  made {item["name"]}{cost}: {number}')

    def remember(self, key, value):
        self.state[key] = value
        with open(self.state_file, 'w') as f:
            json.dump(self.state, f, indent=1)

    def image(self, file, creator):
        """Uploads a picture once and returns its asset number."""
        key = 'image ' + hashlib.sha256(read(file, 'rb')).hexdigest()[:16] + f' {self.u}'
        if key not in self.state:
            request = {'assetType': 'Image', 'displayName': 'Starfall Isles picture', 'description': 'Picture for the page of the game', 'creationContext': {'creator': creator, 'assetPrivacy': 'OpenUse'}}
            answer = self.r.send('POST', '/assets/v1/assets', fields={'request': request}, files={'fileContent': file})
            for _ in range(40):
                if answer.get('done'):
                    break
                self.r.wait(3)
                answer = self.r.send('GET', f'/assets/v1/operations/{answer.get("operationId") or answer["path"].split("/")[-1]}')
            if not answer.get('response'):
                raise Problem(0, f'the picture {file} was not finished: {json.dumps(answer.get("error") or "still working")}')
            self.remember(key, answer['response']['assetId'])
        return self.state[key]

    def step(self, name, work):
        try:
            work()
            self.made += 1
            self.say(f'  {name}: done')
        except Problem as e:
            self.failed += 1
            self.say(f'  {name}: {e}')

    def make_page(self, place, creator):
        self.say('page: name, description, icon and thumbnails')
        if not self.go:
            self.missing += 1
            return self.say(f'  would set the name "{self.page["name"]}", the description, {self.page["serverSize"]} players per server, the icon and {len(self.page["thumbnails"])} thumbnails')

        def text():
            fields = {'displayName': self.page['name'], 'description': self.page['description'], 'serverSize': self.page['serverSize']}
            self.r.send('PATCH', f'/cloud/v2/universes/{self.u}/places/{place}', data=fields, query={'updateMask': 'displayName,description,serverSize'})

        def icon():
            self.r.send('PATCH', f'/assets/v1/assets/{place}', fields={'request': {'assetId': place, 'icon': f'assets/{self.image(self.page["icon"], creator)}'}}, query={'updateMask': 'icon'})

        def thumbnails():
            previews = [{'asset': f'assets/{self.image(t["file"], creator)}', 'altText': t['text']} for t in self.page['thumbnails']]
            self.r.send('PATCH', f'/assets/v1/assets/{place}', fields={'request': {'assetId': place, 'previews': previews}}, query={'updateMask': 'previews'})

        def home():
            base, numbers = f'/thumbnail-personalization-api/v1/universes/{self.u}', []
            for t in self.page['thumbnails'][:5]:
                key = 'home ' + t['file'] + f' {self.u}'
                if key not in self.state:
                    work = list(self.r.send('POST', base + '/thumbnails/uploads', files={'files': t['file']})['fileToOperationIdDict'].values())[0]
                    for _ in range(40):
                        done = (self.r.send('GET', base + '/thumbnails/uploads/status', query={'operationIds': work}).get('uploadThumbnailStatusDict') or {}).get(work)
                        if done and done.get('homepageThumbnailId'):
                            self.remember(key, done['homepageThumbnailId'])
                            break
                        self.r.wait(3)
                    else:
                        raise Problem(0, 'Roblox is still checking the pictures; run this again later')
                numbers.append(self.state[key])
            if self.state.get(f'home set {self.u}') != numbers:
                self.r.send('POST', base + '/personalization/create', data={'homepageThumbnailIds': numbers})
                self.remember(f'home set {self.u}', numbers)

        self.step('name, description and server size', text)
        self.step('icon', icon)
        self.step('thumbnails on the page of the game', thumbnails)
        self.step('thumbnails on the home page', home)

    def publish(self, place):
        rojo = shutil.which('rojo') or shutil.which('rojo', path=os.path.expanduser('~/.cargo/bin'))
        if not rojo:
            self.failed += 1
            return self.say('place: Rojo is not installed here, so the ids go in by hand. In Studio open ReplicatedStorage > Shared > Ids and replace\nits text with the text of src/shared/Ids.luau, then press File > Publish to Roblox.')
        if not self.go:
            self.missing += 1
            return self.say('place: would build the game with the ids and publish it')
        file = os.path.join(ROOT, 'StarfallIsles.rbxl')
        subprocess.run([rojo, 'build', '-o', file], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)

        def send():
            answer = self.r.send('POST', f'/universes/v1/{self.u}/places/{place}/versions', data=read(file, 'rb'), kind='application/octet-stream', query={'versionType': 'Published'})
            self.say(f'  version {answer.get("versionNumber")}')
        self.say('place:')
        self.step('published', send)

    def run(self, parts):
        game = self.r.send('GET', f'/cloud/v2/universes/{self.u}')
        place = game['rootPlace'].split('/')[-1]
        owner = game.get('user') or game.get('group')
        creator = {'groupId' if game.get('group') else 'userId': owner.split('/')[-1]}
        self.say(f'Game: {game.get("displayName")} (place {place})' + ('' if self.go else '\nOnly looking. Add --go to really make these things.'))
        if creator.get('groupId'):
            self.make_badge = None  # a group pays for its badges, and this tool never spends anything
        passes, products = f'/game-passes/v1/universes/{self.u}/game-passes', f'/developer-products/v2/universes/{self.u}/developer-products'
        if 'passes' in parts:
            self.group('passes', self.passes_there, self.make_pass, passes)
        if 'products' in parts:
            self.group('products', self.products_there, self.make_product, products)
        if 'gifts' in parts:
            self.group('gifts', self.products_there, self.make_product, products)
        if 'badges' in parts:
            if self.make_badge:
                self.group('badges', self.badges_there, self.make_badge)
            else:
                self.say('badges: this game belongs to a group, please make them on the Creator Dashboard')
        if 'page' in parts:
            self.make_page(place, creator)
        if 'place' in parts:
            self.publish(place)
        self.say(f'\n{self.made} made, {self.failed} failed, {self.missing} still to do')
        if self.go and self.made and 'place' not in parts:
            self.say('The ids are in src/shared/Ids.luau. Run this with --only place to publish the game with them.')
        if not self.ids.club:
            self.say('The Starfall Club has to be made by hand (see tools/launch/GUIDE.md); its id goes into src/shared/Ids.luau.')
        return self.failed == 0


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument('--universe', type=int, required=True, help='the universe ID (Creator Dashboard > three dots on the game > Copy Universe ID)')
    a.add_argument('--go', action='store_true', help='really make things')
    a.add_argument('--update', action='store_true', help='also bring existing passes and products up to date')
    a.add_argument('--only', default=','.join(PARTS), help='some of: passes, products, gifts, badges, page, place')
    a = a.parse_args()
    parts = a.only.split(',')
    unknown = set(parts) - set(PARTS) - {'place'}
    if unknown:
        sys.exit(f'unknown part: {", ".join(unknown)}')
    key = os.environ.get('ROBLOX_API_KEY')
    if not key:
        link = 'https://create.roblox.com/dashboard/credentials?' + urllib.parse.urlencode([('prefill', '1')] + [('scope', s.format(u=a.universe)) for s in SCOPES])
        sys.exit(f'Please set ROBLOX_API_KEY first. This link opens the form with the right permissions ticked:\n{link}')
    try:
        ok = Launch(Roblox(key), a.universe, a.go, a.update).run(parts)
    except Problem as e:
        sys.exit(f'Could not open the game {a.universe}. Is the universe ID right, and may the key use this game?\n{e}')
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
