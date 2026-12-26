local parent = script:FindFirstAncestor("UsageTracker").Parent
local Cryo = require(parent.Cryo)

local isReactComponent = require(script.Parent.isReactComponent)
local UsageGraph = require(script.Parent.UsageGraph)

local function trackMemberAccess(p: string, items, callback)
	local dict = {}
	local set = {}
	local fn = callback or isReactComponent

	local function wrap(p: string, items)
		local dict2 = {}
		local self = {}

		for k, item in items do
			if k == "__index" or typeof(k) ~= "string" then
				continue
			end
			local text = p .. "." .. k
			if fn(item) then
				dict[text] = {}
				dict2[k] = item
			elseif typeof(item) == "table" and not set[item] then
				self[k] = wrap(text, item)
			else
				self[k] = item
			end

			set[item] = true
		end

		return setmetatable(self, {
			__index = function(_, key)
				local entry = dict2[key]
				if not entry then
					return rawget(self, key)
				end
				local text = p .. "." .. key
				local dmPath, lineNumber = debug.info(2, "sl")
				dict[text] = Cryo.List.join(dict[text], {
					{
						dmPath = dmPath,
						lineNumber = lineNumber,
					},
				})
				return entry
			end,
		})
	end

	local wrapped = wrap(p, items)
	wrapped[UsageGraph.UsageGraphKey] = dict

	return wrapped
end

return trackMemberAccess