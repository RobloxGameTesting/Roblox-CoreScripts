local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent
local Promise = require(parent.Promise)
local Cryo = require(parent.Cryo)

local LuauPolyfill = require(parent.LuauPolyfill)

local function hydrateEmptyIdsHelper(data)
	local ids = data.ids
	local selector = data.selector
	local hydrate = data.hydrate

	if not ids then
		return Promise.resolve()
	end

	local filtered = Cryo.List.filter(ids, function(id)
		return selector(id) == nil
	end)

	return if #filtered > 0 then hydrate(filtered) else Promise.resolve()
end

return hydrateEmptyIdsHelper