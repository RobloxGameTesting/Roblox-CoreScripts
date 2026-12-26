local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local types = require(script.Parent.Parent.types)

local navigationEventPrefix = require(TimeToInteractiveTracker.Utils.navigationEventPrefix)
local logTTIDiscard = require(TimeToInteractiveTracker.Utils.logTTIDiscard)
local hasNavigationCommitted = require(TimeToInteractiveTracker.Utils.hasNavigationCommitted)

return function(callback, dict)
	return function(key: string)
		local texts = {}
		local set = {}
		callback(function(items)
			local item = items[key]
			if item == nil or item.startTime == nil then
				return items
			end

			for text, item2 in items do
				if
					text ~= key
					and string.sub(text, 1, #navigationEventPrefix) == navigationEventPrefix
					and item2 ~= nil
					and item2.startTime ~= nil
					and not item2.sent
					and item2.startTime < item.startTime
				then
					table.insert(texts, text)
					if hasNavigationCommitted(item2) then
						set[text] = true
					end
				end
			end
			if #texts == 0 then
				return items
			end
			local clone = table.clone(items)
			for _, text in texts do
				clone[text] = nil
			end
			return clone
		end)

		for _, text in texts do
			dict[text] = true
			if set[text] then
				logTTIDiscard(text, "superseded")
			end
		end
	end
end