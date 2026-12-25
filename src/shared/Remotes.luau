--!strict
-- The whole client/server API. rate = calls per second allowed, burst = short spike allowed.
return {
	ToServer = {
		Ready = { rate = 0.5, burst = 3 },
		Tap = { rate = 9, burst = 14 }, -- monster id
		Roll = { rate = 2, burst = 4 }, -- the server also keeps its own roll timer
		SetPool = { rate = 2, burst = 4 }, -- island to roll from, 0 = newest
		Equip = { rate = 6, burst = 10 }, -- uid
		EquipBest = { rate = 1, burst = 3 },
		LockPet = { rate = 6, burst = 10 }, -- uid
		DeletePets = { rate = 2, burst = 4 }, -- { uid }
		Fuse = { rate = 4, burst = 8 }, -- uid
		FuseAll = { rate = 0.5, burst = 2 },
		Enchant = { rate = 3, burst = 5 }, -- uid
		OpenChest = { rate = 1, burst = 3 }, -- island
		UnlockZone = { rate = 2, burst = 4 },
		Teleport = { rate = 1, burst = 3 }, -- "hub" | "foundry" | "meteor" | "world2" | "world3" | island
		BuyNode = { rate = 8, burst = 16 }, -- id of a node of the skill tree
		BuySkill = { rate = 6, burst = 10 }, -- id
		Rebirth = { rate = 1, burst = 2 },
		BuyMachine = { rate = 10, burst = 20 }, -- index
		CollectFoundry = { rate = 2, burst = 4 },
		UsePotion = { rate = 3, burst = 5 }, -- id
		ClaimMain = { rate = 2, burst = 4 },
		ClaimDaily = { rate = 2, burst = 4 }, -- slot
		ClaimStreak = { rate = 1, burst = 2 },
		ClaimGift = { rate = 2, burst = 6 }, -- index
		ClaimIndex = { rate = 2, burst = 10 },
		Redeem = { rate = 0.5, burst = 3 }, -- code
		Setting = { rate = 4, burst = 8 }, -- key, value
		TradeRequest = { rate = 0.5, burst = 3 }, -- userId
		TradeRespond = { rate = 1, burst = 3 }, -- userId, accept
		TradePet = { rate = 8, burst = 16 }, -- uid
		TradeGems = { rate = 4, burst = 8 }, -- amount
		TradeReady = { rate = 2, burst = 4 }, -- ready
		TradeCancel = { rate = 1, burst = 3 },
		Buy = { rate = 1, burst = 4 }, -- "pass" | "product", key
		GiftItem = { rate = 0.5, burst = 3 }, -- key, userId
		JoinClub = { rate = 0.5, burst = 3 },
		WatchAd = { rate = 0.2, burst = 2 },
		ClaimFree = { rate = 1, burst = 3 },
		ClaimStars = { rate = 2, burst = 4 },
		BuyStyle = { rate = 2, burst = 4 }, -- id
		WearStyle = { rate = 4, burst = 8 }, -- id
		Ride = { rate = 2, burst = 5 }, -- on and off a board
		PickBoard = { rate = 4, burst = 8 }, -- id
		Cast = { rate = 1, burst = 3 }, -- x, z
		Reel = { rate = 2, burst = 4 }, -- won
		ForgeCharm = { rate = 5, burst = 12 }, -- id
		WearCharm = { rate = 5, burst = 12 }, -- id
		StartRace = { rate = 1, burst = 3 }, -- course
		LeaveRace = { rate = 1, burst = 3 },
		SendTrip = { rate = 2, burst = 5 }, -- card, place, { uid }
		OpenTrip = { rate = 3, burst = 6 }, -- dock
		NewTrips = { rate = 0.5, burst = 2 },
		JoinRaid = { rate = 1, burst = 3 },
		LeaveRaid = { rate = 1, burst = 3 },
		TakeStar = { rate = 3, burst = 8 }, -- id of a lost star
		ClaimAward = { rate = 5, burst = 10 }, -- achievement
		WearTitle = { rate = 3, burst = 6 }, -- achievement
		BuyRod = { rate = 2, burst = 4 },
		BuyBoard = { rate = 2, burst = 4 }, -- id
		Want = { rate = 30, burst = 60 }, -- { model }
		Dev = { rate = 5, burst = 10 }, -- command
	},
	ToClient = {
		"State",
		"Loot",
		"Rolled",
		"RareRoll",
		"Enchanted",
		"Notify",
		"Weather",
		"Meteor",
		"Trade",
		"TradeAsk",
		"Offline",
		"Celebrate",
		"Bite",
		"Caught",
		"StarTaken",
		"RaidStrike",
		"RaidHurt",
		"RaidOver",
		"Forged",
		"RaceOver",
		"TripBack",
		"Model",
	},
}
