local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local DataHydration = require(parent.DataHydration)
local result = require(parent.Loggers).Logger:new(script.Name)

local createVipServerFriendsAllowedStore = require(GameInvite.Stores.createVipServerFriendsAllowedStore)
local getVipServerFriendsAllowedStore = require(GameInvite.Stores.getVipServerFriendsAllowedStore)

local DataStatus = DataHydration.DataStatus

local function useFriendsAllowedToggleViewModel(data)
	local vipServerFriendsAllowedStore = getVipServerFriendsAllowedStore(false)
	local vipServerId = data.vipServerId

	local fetchFriendsAllowed = React.useMemo(function()
		return vipServerFriendsAllowedStore.getAndFetchFriendsAllowed(vipServerId)
	end, { vipServerFriendsAllowedStore, vipServerId })
	local signalState = SignalsReact.useSignalState(fetchFriendsAllowed.data)
	local signalState2 = SignalsReact.useSignalState(fetchFriendsAllowed.status)

	local state, setState = React.useState(false)
	local hasSaveFailed, setHasSaveFailed = React.useState(false)
	local ref = React.useRef(true)
	React.useEffect(function()
		return function()
			ref.current = false
		end
	end, {})

	local onActivated = React.useCallback(function(flag: boolean)
		setState(true)
		setHasSaveFailed(false)

		vipServerFriendsAllowedStore.setFriendsAllowed(vipServerId, flag)
			:catch(function(err)
				result:warning(`Failed to update friendsAllowed: {err.errorMessage or err}`)
				if ref.current then
					setHasSaveFailed(true)
				end
			end)
			:finally(function()
				if ref.current then
					setState(false)
				end
			end)
	end, { vipServerFriendsAllowedStore, vipServerId })

	local isFailed = signalState2 == DataStatus.Failed
	local onHeightChanged = data.onHeightChanged
	React.useEffect(function()
		if isFailed then
			onHeightChanged(0)
		end
	end, { isFailed, onHeightChanged })

	if isFailed then
		return nil
	end

	return {
		layoutOrder = data.layoutOrder,
		isChecked = signalState ~= nil and signalState.friendsAllowed,
		isDisabled = signalState2 ~= DataStatus.Ready or state,
		hasSaveFailed = hasSaveFailed,
		onActivated = onActivated,
		onHeightChanged = onHeightChanged,
	}
end

return useFriendsAllowedToggleViewModel