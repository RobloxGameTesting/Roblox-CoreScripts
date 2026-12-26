local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local SharedFlags = require(parent.SharedFlags)
local FFlagConnectionManagementChips = SharedFlags.FFlagConnectionManagementChips
local FFlagFriendsDeepLinkScrollToCandidates = SharedFlags.FFlagFriendsDeepLinkScrollToCandidates
local DataHydration = require(parent.DataHydration)
local GraphQLServer = require(parent.GraphQLServer)

local trustedConnectionsStore =
	if FFlagConnectionManagementChips then DataHydration.TrustedConnections.TrustedConnectionsStore.get() else nil

local function useDecoratedTrustedConnections(options)
	if not FFlagConnectionManagementChips then
		if FFlagFriendsDeepLinkScrollToCandidates then
			return { friends = {}, isLoading = false }
		end
		return nil
	end

	local userTrustedConnections = trustedConnectionsStore.getUserTrustedConnections()
	local signalState = SignalsReact.useSignalState(userTrustedConnections.data)

	local signalState2
	if FFlagFriendsDeepLinkScrollToCandidates then
		signalState2 = SignalsReact.useSignalState(userTrustedConnections.status)
	end

	local result = React.useMemo(function()
		if not options then
			return {}
		end

		local idSet = {}
		for _, option in options do
			idSet[option.id] = true
		end
		return idSet
	end, { options })

	local result2 = React.useMemo(function()
		if not signalState then
			return {}
		end

		local idSet = {}
		for _, state in signalState do
			idSet[state.id] = true
		end
		return idSet
	end, { signalState })

	local friends = React.useMemo(function()
		if not signalState then
			return {}
		end

		local filtered = Cryo.List.filter(options or {}, function(option)
			return result2[option.id] == true
		end)

		local filtered2 = Cryo.List.filter(signalState, function(p)
			return result[p.id] ~= true
		end)

		return Cryo.List.join(filtered, filtered2)
	end, { result2, signalState, result })

	if not FFlagFriendsDeepLinkScrollToCandidates then
		return friends
	end
	return {
		friends = friends,
		isLoading = signalState2 == DataHydration.DataStatus.NotReady,
	}
end

return useDecoratedTrustedConnections