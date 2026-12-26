local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Config = require(ExpChat.Config)
local ChatLayoutOffsetsReset = require(ExpChat.Actions.ChatLayoutOffsetsReset)

local ChatWindowLayoutCounters = require(script.Parent.ChatWindowLayoutCounters)
local ChatWindowLayoutRules = require(script.Parent.ChatWindowLayoutRules)

local set = {}

local function reportFailure(name: string, p) -- 3 equivalent calls inferred from this helper
	local text = `{name}:{p}`
	if not set[text] then
		set[text] = true
		ChatWindowLayoutCounters.reportFailed(name, p)
	end
end

local function resetToDefaults() -- 2 equivalent calls inferred from this helper
	Config.resetToDefaults()
	local store = ExpChatShared.context.store
	if store then
		store:dispatch(ChatLayoutOffsetsReset())
	end
end

local function matches(p, p2): boolean
	for k, fn in p.match do
		if k == "developer" then
			for k2, fn2 in fn do
				local entry = p2.developer[k2]
				local v = if type(fn2) == "function" then fn2(entry) else entry == fn2
				if not v then
					return false
				end
			end
		else
			local entry = p2[k]
			local v = if type(fn) == "function" then fn(entry) else entry == fn
			if not v then
				return false
			end
		end
	end
	return true
end

local function findActiveRule(label, items)
	for _, item in items do
		local success, result = pcall(matches, item, label)
		if not success then
			reportFailure(item.name, "match") -- inferred equivalent call
		elseif result then
			local success2, result2 = pcall(item.isActive, label)
			if not success2 then
				reportFailure(item.name, "isActive") -- inferred equivalent call
			elseif result2 then
				return item
			end
		end
	end
	return nil
end

return function(p, items, p2)
	local activeRule = findActiveRule(p, items)
	if activeRule == p2 then
		return activeRule
	end
	resetToDefaults() -- inferred equivalent call

	if activeRule == nil then
		return nil
	end

	local success = pcall(activeRule.applyLayout, p)
	if not success then
		resetToDefaults() -- inferred equivalent call
		reportFailure(activeRule.name, "applyLayout") -- inferred equivalent call
		return nil
	end
	return activeRule
end