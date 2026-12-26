local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)

local Package = script.Parent.Parent
local Actions = Package.Actions
local AddGameStat = require(Actions.AddGameStat)
local RemoveGameStat = require(Actions.RemoveGameStat)
local SetGameStatText = require(Actions.SetGameStatText)
local SetGameStatAddId = require(Actions.SetGameStatAddId)

local FFlagLeaderstatsWithASideOfClient = require(Package.Flags.FFlagLeaderstatsWithASideOfClient)

local FormatStatString = require(Package.FormatStatString)

local function gameStatsComp(data, data2)
	if data.isPrimary ~= data2.isPrimary then
		return data.isPrimary
	end
	if data.priority == data2.priority then
		if FFlagLeaderstatsWithASideOfClient then
			local serverAddId, serverAddId2 = data.serverAddId, data2.serverAddId
			if serverAddId and serverAddId2 then
				return serverAddId < serverAddId2
			end
		end
		return data.addId < data2.addId
	end
	return data.priority > data2.priority
end

local count = 0

local function GameStats(list, data)
	list = list or {}

	if data.type == AddGameStat.name then
		local addId
		local serverAddId
		local text = FormatStatString(nil)
		local list2 = {}
		for _, item in ipairs(list) do
			if item.name == data.statName then
				addId = item.addId
				text = item.text
				if FFlagLeaderstatsWithASideOfClient then
					serverAddId = item.serverAddId
				end
			else
				table.insert(list2, item)
			end
		end
		count += 1
		list2 = Cryo.List.join(list2, {
			{
				name = data.statName,
				text = text,
				addId = addId or count,
				isPrimary = data.isPrimary,
				priority = data.priority,
				serverAddId = serverAddId,
			},
		})
		table.sort(list2, gameStatsComp)
		return list2
	elseif data.type == RemoveGameStat.name then
		return Cryo.List.filter(list, function(item)
			return item.name ~= data.statName
		end)
	elseif data.type == SetGameStatText.name then
		return Cryo.List.map(list, function(item)
			return item.name == data.statName and Cryo.Dictionary.join(item, { text = data.text }) or item
		end)
	end
	if FFlagLeaderstatsWithASideOfClient and data.type == SetGameStatAddId.name then
		local mapped = Cryo.List.map(list, function(item)
			return item.name == data.statName and Cryo.Dictionary.join(item, { serverAddId = data.serverAddId }) or item
		end)

		table.sort(mapped, gameStatsComp)
		return mapped
	end

	return list
end

return GameStats