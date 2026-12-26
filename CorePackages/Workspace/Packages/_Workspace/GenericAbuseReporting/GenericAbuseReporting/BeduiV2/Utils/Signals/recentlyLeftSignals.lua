local Players = game:GetService("Players")

local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Signals = require(parent.Signals)

local function createRecentlyLeftStore(callback)
	local fn = callback or os.clock
	local signal, fn2 = Signals.createSignal({})
	local computed = Signals.createComputed(function(p)
		local result = {}
		for k in signal(p) do
			result[k] = true
		end
		return result
	end)
	local done = false

	local function prune(items)
		local result = fn()
		local result2 = {}
		for k, item in items do
			if result - item.leftAtClock <= 120 then
				result2[k] = item
			end
		end
		return result2
	end

	local function handlePlayerRemoving(player)
		local localPlayer = Players.LocalPlayer
		if localPlayer and player.UserId == localPlayer.UserId then
			return
		end
		local clone = table.clone(signal(false))
		clone[tostring(player.UserId)] = {
			userId = player.UserId,
			username = player.Name,
			displayName = player.DisplayName,
			leftAtClock = fn(),
		}
		fn2(prune(clone))
	end

	local function handlePlayerAdded(player)
		local result = signal(false)
		if result[tostring(player.UserId)] == nil then
			return
		end
		local clone = table.clone(result)
		clone[tostring(player.UserId)] = nil
		fn2(prune(clone))
	end

	local function init()
		if done then
			return
		end
		done = true
		Players.PlayerRemoving:Connect(handlePlayerRemoving)
		Players.PlayerAdded:Connect(handlePlayerAdded)
	end

	local function getRecentlyLeft()
		local result = prune(signal(false))
		local recentlyLeft = {}
		for _, v in result do
			table.insert(recentlyLeft, {
				userId = v.userId,
				username = v.username,
				displayName = v.displayName,
			})
		end
		return recentlyLeft
	end

	local function getRecentlyLeftIds()
		return computed
	end

	return {
		init = init,
		getRecentlyLeft = getRecentlyLeft,
		getRecentlyLeftIds = getRecentlyLeftIds,
		handlePlayerRemoving = handlePlayerRemoving,
		handlePlayerAdded = handlePlayerAdded,
	}
end

local recentlyLeftStore = createRecentlyLeftStore()

return {
	init = recentlyLeftStore.init,
	getRecentlyLeft = recentlyLeftStore.getRecentlyLeft,
	getRecentlyLeftIds = recentlyLeftStore.getRecentlyLeftIds,

	handlePlayerRemoving = recentlyLeftStore.handlePlayerRemoving,
	handlePlayerAdded = recentlyLeftStore.handlePlayerAdded,
	createRecentlyLeftStore = createRecentlyLeftStore,
}