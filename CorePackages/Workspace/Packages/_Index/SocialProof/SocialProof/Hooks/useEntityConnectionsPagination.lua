local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local React = require(parent.React)
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue
local Cryo = require(parent.Cryo)
local NetworkingSocialProof = require(SocialProof.Networking.NetworkingSocialProof)
local Constants = require(SocialProof.Common.Constants)
local Enums = require(SocialProof.Common.Enums)

local function useEntityConnectionsPagination(data)
	local dispatch = useDispatch()
	local entityId = data.entityId
	local entityType = data.entityType
	local connectionType = data.connectionType

	local isLoading, setIsLoading = useState(false)
	local hasMore, setHasMore = useState(true)
	local err, setError = useState(nil)
	local cursor, setCursor = useState("")
	local userIds, setUserIds = useState({})
	local ref = useRef(true)
	local totalConnections, setTotalConnections = useState(0)

	local result = useSelector(function(dict)
		local connectionsByEntityId = dict[Constants.RODUX_KEY].ConnectionsByEntityId or {}
		local text = string.format("%s.%s.%s", connectionType, entityType, entityId)
		return getDeepValue(connectionsByEntityId, text) or {}
	end)

	useEffect(function()
		if not result.userIds then
			return
		end

		local userIds2 = result.userIds

		local sum = #userIds + #userIds2
		local totalConnections = result.totalConnections or 0
		local flag = sum < totalConnections
		setTotalConnections(totalConnections)
		setHasMore(flag)
		setCursor(tostring(sum))

		setUserIds(function(p)
			return Cryo.List.join(p, userIds2)
		end)
	end, { result.userIds, result.totalConnections })

	local fetchPage = useCallback(function()
		if isLoading or not hasMore then
			return
		end

		setIsLoading(true)
		setError(nil)

		local v = {
			entityId = entityId,
			entityType = entityType,
			connectionType = connectionType,
			cursor = cursor,
		}

		dispatch(NetworkingSocialProof.GetConnectionsByEntityId.API(v))
			:andThen(function()
				if ref.current then
					setIsLoading(false)
				end
			end)
			:catch(function(err)
				if ref.current then
					setIsLoading(false)
					setError(err)
				end
			end)
	end, { cursor, isLoading, hasMore, entityId, entityType, connectionType, dispatch })

	local reset = useCallback(function()
		setUserIds({})
		setHasMore(true)
		setIsLoading(false)
		setError(nil)
	end, {})

	useEffect(function()
		if entityId and entityType and connectionType and not result.userIds then
			fetchPage()
		end
	end, { entityId, entityType, connectionType, result.userIds })

	return {
		userIds = userIds,
		isLoading = isLoading,
		hasMore = hasMore,
		error = err,
		fetchPage = fetchPage,
		reset = reset,
		totalConnections = totalConnections,
	}
end

return useEntityConnectionsPagination