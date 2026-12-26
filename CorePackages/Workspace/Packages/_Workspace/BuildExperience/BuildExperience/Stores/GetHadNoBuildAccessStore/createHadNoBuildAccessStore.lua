local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local BuildAppStorage = require(BuildExperience.Storage.BuildAppStorage)

local getCurrentUserId = LocalUserIdStore.getCurrentUserId

local function createHadNoBuildAccessStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(function()
		return BuildAppStorage.getHadNoBuildAccess(getCurrentUserId(false))
	end)

	local function setHadNoBuildAccess(hadNoBuildAccess: boolean)
		local currentUserId = getCurrentUserId(false)
		if (tonumber(currentUserId) or 0) <= 0 then
			return
		end
		BuildAppStorage.setHadNoBuildAccess(currentUserId, hadNoBuildAccess)
		fn(hadNoBuildAccess)
	end

	return {
		getHadNoBuildAccess = sessionScopedSignal,
		setHadNoBuildAccess = setHadNoBuildAccess,
	}
end

return createHadNoBuildAccessStore