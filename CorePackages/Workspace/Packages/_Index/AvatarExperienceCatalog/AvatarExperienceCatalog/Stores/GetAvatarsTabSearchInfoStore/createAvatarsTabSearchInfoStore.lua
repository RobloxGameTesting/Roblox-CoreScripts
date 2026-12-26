local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createAvatarsTabSearchInfoStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(nil)

	local sessionScopedSignal2, fn2 = createSessionScopedSignal(nil)

	local function setAvatarsTabSearchInfo(p: string, avatarsTabSearchInfo: string)
		SignalsExperimental.batch(function()
			fn(p)
			fn2(avatarsTabSearchInfo)
		end)
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn(nil)
			fn2(nil)
		end)
	end

	return {
		getSearchUuid = sessionScopedSignal,
		getKeyword = sessionScopedSignal2,
		setAvatarsTabSearchInfo = setAvatarsTabSearchInfo,
		reset = reset,
	}
end

return createAvatarsTabSearchInfoStore