function pretty(o)
	if type(o) == "table" then
		if o.pretty then
			return o:pretty()
		end
		local s = "{ "
		for kay, v in pairs(o) do
			local k = kay
			if type(k) ~= "number" then
				k = '"' .. k .. '"'
			end
			s = s .. "[" .. k .. "] = " .. pretty(v) .. ","
		end
		return s .. "} "
	else
		return tostring(o)
	end
end

Card = {
	new = function(self, card)
		card = card or {}
		local instance = {
			name = card.name,
			cost = card.cost,
			effect = card.effect,
		}
		setmetatable(instance, { __index = self })
		return instance
	end,
}

CardPool = {
	getDude = function(n)
		local dudeN = {
			name = "Sumon Dude " .. n,
			cost = { 1, n },
			effect = function(self, match, player)
				local p
				if player == 1 then
					p = "p1"
				else
					p = "p2"
				end
				match[p].hand = match[p].hand - self.cost[1]
				match[p].mana = match[p].mana - self.cost[2]
				table.insert(match.board[player], Creature:new(n, n))
			end,
		}
		return dudeN
	end,

	dude = {
		name = "Sumon Dude",
		cost = { 1, 1 },
		effect = function(self, match, player)
			local p
			if player == 1 then
				p = "p1"
			else
				p = "p2"
			end
			match[p].hand = match[p].hand - self.cost[1]
			match[p].mana = match[p].mana - self.cost[2]
			table.insert(match.board[player], Creature:new(1, 1))
		end,
	},

	miner = {
		name = "Sumon Mana Miner",
		cost = { 1, 0 },
		effect = function(self, match, player)
			local p
			if player == 1 then
				p = "p1"
			else
				p = "p2"
			end
			match[p].hand = match[p].hand - self.cost[1]
			match[p].mana = match[p].mana - self.cost[2]
			table.insert(match.board[player], Creature:new("M", "M", false))
			match.board[player][#match.board[player]].mine = function(self)
				self.tapped = true
				match[p].mana = match[p].mana + 1
			end
		end,
	},

	divination = {
		mame = "Divination",
		cost = { 1, 3 },
		effect = function(self, match, player)
			local p
			if player == 1 then
				p = "p1"
			else
				p = "p2"
			end
			match[p].hand = match[p].hand - self.cost[1]
			match[p].mana = match[p].mana - self.cost[2]
			match[p].hand = match[p].hand + 2
		end,
	},
}

Creature = {
	new = function(self, power, toughness, tapped)
		if tapped == nil then
			tapped = "sick"
		end
		local instance = {
			power = power,
			toughness = toughness,
			tapped = tapped,
		}
		setmetatable(instance, { __index = self })
		return instance
	end,

	pretty = function(self)
		local t
		if self.tapped then
			t = "tapped"
		elseif self.tapped == "sick" then
			t = "sick"
		else
			t = ""
		end
		return "Creature(" .. self.power .. "/" .. self.toughness .. t .. ")"
	end,

	attack = function(self, otherCreature)
		if otherCreature.hp then
			self.tapped = true
			otherCreature.hp = otherCreature.hp - self.power
			return
		end
		self.tapped = true
		self.toughness = self.toughness - otherCreature.power
		self.tapped = true
		otherCreature.toughness = otherCreature.toughness - self.power
	end,
}

Player = {
	new = function(self)
		local instance = {
			hp = 10,
			cards = 20,
			hand = 0,
			mana = 0,
		}
		setmetatable(instance, { __index = self })
		return instance
	end,
}

Match = {
	display = function(self)
		local p1_board = ""
		if #self.board[1] == 0 then
			p1_board = "empty board"
		else
			for i = 1, #self.board[1] do
				p1_board = p1_board .. "  " .. i .. "  |"
			end
			p1_board = p1_board .. "\n"
			for _, creature in pairs(self.board[1]) do
				p1_board = p1_board .. " " .. creature.power .. "/" .. creature.toughness
				if creature.tapped == "tapped" or creature.tapped == true then
					p1_board = p1_board .. "T"
				elseif creature.tapped == "sick" then
					p1_board = p1_board .. "S"
				else
					p1_board = p1_board .. " "
				end
				p1_board = p1_board .. "|"
			end
		end

		local p2_board = ""
		for i = 1, #self.board[2] do
			p2_board = p2_board .. "  " .. i .. "  |"
		end
		p2_board = p2_board .. "\n"
		if #self.board[2] == 0 then
			p2_board = "empty board"
		else
			for _, creature in pairs(self.board[2]) do
				p2_board = p2_board .. " " .. creature.power .. "/" .. creature.toughness
				if creature.tapped then
					p2_board = p2_board .. "T"
				else
					p2_board = p2_board .. " "
				end
				p2_board = p2_board .. "|"
			end
		end

		local str = ""
			.. "================================\n"
			.. ("turn = " .. self.turn[1] .. " | p" .. self.turn[2] .. " on the play")
			.. "\n===============================\n\n"
			.. ("p1: " .. pretty(self.p1))
			.. "\n-------------------------------\n"
			.. p1_board
			.. "\n- - - - - - - - - - - - - - - -\n"
			.. p2_board
			.. "\n-------------------------------\n"
			.. ("p2: " .. pretty(self.p2))
		return str
	end,

	new = function(self)
		local instance = {
			p1 = Player:new(),
			p2 = Player:new(),
			board = { {}, {} },
			turn = { 0, 2 },
		}
		setmetatable(instance, { __index = self })
		return instance
	end,

	pretty = function(self)
		return "Match{\np1="
			.. pretty(self.p1)
			.. "\np2="
			.. pretty(self.p2)
			.. "\nboard="
			.. pretty(self.board)
			.. "\nturn="
			.. pretty(self.turn)
			.. "\n}"
	end,

	play = function(self, player, card)
		local s = self
		card:effect(s, player)
	end,

	advance = function(self)
		if self.turn[2] == 1 then
			for _, creature in pairs(self.board[2]) do
				creature.tapped = false
			end
			self.turn[2] = 2
			self.p2.cards = self.p2.cards - 1
			self.p2.hand = self.p2.hand + 1
		else
			for _, creature in pairs(self.board[1]) do
				creature.tapped = false
			end
			self.turn[2] = 1
			self.turn[1] = self.turn[1] + 1
			self.p1.hand = 1 + self.p1.hand
			self.p1.cards = self.p1.cards - 1
		end
		for _, board in ipairs(self.board) do
			for i, creature in ipairs(board) do
				if type(creature.toughness) == "number" then
					if creature.toughness <= 0 then
						table.remove(board, i)
					end
				end
			end
		end
		self.p1.mana = 0
		self.p2.mana = 0
	end,
}

--[[
myCreature = Creature:new(2, 2)
theirCreature = Creature:new(3, 3)

myCreature:attack(theirCreature)

match = Match:new()
dude = CardPool.dude
match:play(1, dude)
match:play(2, dude)
match.board[1][1]:attack(match.board[2][1])
match.board[2][1]:attack(match.board[1][1])
print(pretty(match))
match:advance()
print(pretty(match))
match:advance()
print(pretty(match))
]]

--[[
match = Match:new()
dude = CardPool.dude
match:play(1, dude)
match:play(1, dude)
match:play(1, dude)
match:play(1, dude)
match.board[1][3]:attack(match.p2)
match:play(2, dude)
print(match:display())
match:advance()
print(match:display())
]]

--[[
match = Match:new()
dude = CardPool.dude
miner = CardPool.miner
match:play(1, dude)
match:play(1, miner)
match:play(1, dude)
match:play(2, dude)
match.board[2][1]:attack(match.board[1][1])
print(match:display())
match:advance()
print(match:display())
match.board[1][1]:mine()
print(match:display())
]]

match = Match:new()
dudes = {}
for n = 1, 9, 1 do
	dudes[n] = CardPool.getDude(n)
end
dude1 = dudes[1]
dude2 = dudes[2]
dude3 = dudes[3]
dude4 = dudes[4]
dude5 = dudes[5]
dude6 = dudes[6]
dude7 = dudes[7]
dude8 = dudes[8]
dude9 = dudes[9]
miner = CardPool.miner
divination = CardPool.divination
match:advance()

function turn()
	match:advance()
	print(match:display())
end

function play(card)
	local player = match.turn[2]
	local p
	if player == 1 then
		p = "p1"
	else
		p = "p2"
	end
	if card.cost[1] > match[p].hand then
		print("invalid play, not enough cards in hand")
		return
	elseif card.cost[2] > match[p].mana then
		print("invalid play, not enough mana")
		return
	end
	match:play(player, card)
	print(match:display())
end

function attack(myId, theirId)
	local me = match.turn[2]
	local them
	local p
	if me == 1 then
		them = 2
		p = "p2"
	else
		them = 1
		p = "p1"
	end

	local myCreature = match.board[me][myId] or nil
	if myCreature == nil then
		print("invalid move, I don't have a creature at chosen id")
		return
	end
	if myCreature.tapped == true or myCreature.tapped == "sick" then
		print("invalid move, can't attack with tapped creatures, nor with creatures summoned this turn")
		return
	end

	local theirCreature
	if theirId == nil then
		theirCreature = match[p]
	else
		theirCreature = match.board[them][theirId] or nil
	end
	if theirCreature == nil then
		print("invalid move, opponent has no creature at chosen id")
		return
	end
	if myCreature.toughness == "M" or theirCreature.toughness == "M" then
		print("invlaid move, miners can't participate in attacks")
		return
	end
	match.board[me][myId]:attack(theirCreature)
	print(match:display())
end

function mine()
	local player = match.turn[2]
	local p
	if player == 1 then
		p = "p1"
	else
		p = "p2"
	end
	for _, creature in pairs(match.board[player]) do
		if creature.toughness == "M" then
			creature:mine()
		end
	end
	print(match:display())
end

print(match:display())
