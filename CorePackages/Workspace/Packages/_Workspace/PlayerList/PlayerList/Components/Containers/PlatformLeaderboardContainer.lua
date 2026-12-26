local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local PlatformLeaderboardsClient = require(parent2.PlatformLeaderboardsClient)
local SharedFlags = require(parent2.SharedFlags)

local PlatformLeaderboardStoreContext = require(parent.Common.PlatformLeaderboardStoreContext)

local FFlagPlatformLeaderboardPersistStoreOnRemount = SharedFlags.FFlagPlatformLeaderboardPersistStoreOnRemount

local PlatformLeaderboardClientStore = PlatformLeaderboardsClient.PlatformLeaderboardClientStore

local function fn(p)
	local platformLeaderboardClientStore
	if FFlagPlatformLeaderboardPersistStoreOnRemount and p.store == nil then
		platformLeaderboardClientStore = PlatformLeaderboardsClient.getPlatformLeaderboardClientStore()
	end

	local platformLeaderboardClientStore2 = React.useMemo(function()
		if FFlagPlatformLeaderboardPersistStoreOnRemount or p.store ~= nil or not PlatformLeaderboardClientStore then
			return nil
		end
		return PlatformLeaderboardClientStore.new()
	end, {})

	React.useEffect(function()
		return function()
			if not FFlagPlatformLeaderboardPersistStoreOnRemount and platformLeaderboardClientStore2 then
				platformLeaderboardClientStore2:destroy()
			end
		end
	end, { platformLeaderboardClientStore2 })

	local store = p.store or platformLeaderboardClientStore or platformLeaderboardClientStore2
	if store == nil then
		return p.children
	end
	return React.createElement(PlatformLeaderboardStoreContext.Provider, { value = store }, p.children)
end

return React.memo(fn)