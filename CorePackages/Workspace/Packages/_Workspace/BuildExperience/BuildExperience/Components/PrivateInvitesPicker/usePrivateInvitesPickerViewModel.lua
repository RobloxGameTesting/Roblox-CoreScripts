local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Logger = require(parent.Loggers).Logger

local getPrivatePlaytestersStore = require(parent.DataHydration.PrivatePlaytesters).getPrivatePlaytestersStore
local FriendsStore = require(parent.DataHydration.Friends).FriendsStore
local searchFriendsAsync = require(script.Parent.searchFriendsAsync)
local useUserPicker = require(BuildExperience.Components.UserPicker.useUserPicker)
local UserPickerTypes = require(BuildExperience.Components.UserPicker.UserPickerTypes)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local PrivateInvitesPickerView = require(script.Parent.PrivateInvitesPickerView)
local FFlagBuildExperiencePlaytesterAddTelemetry = require(BuildExperience.Flags.FFlagBuildExperiencePlaytesterAddTelemetry)

local byResponseCode = {
	[1] = "invalid_universe",
	[2] = "unauthorized",
	[48] = "invalid_request",
	[49] = "limit_exceeded",
	[50] = "update_failed",
	[51] = "safety_check",
}

local function getAddFailureParameters(p, count: number)
	local v = if type(p) == "table" then p else nil
	local responseCode = if v ~= nil then tonumber(v.responseCode) else nil
	local response = if v ~= nil and type(v.response) == "table" then v.response else nil

	local statusCode = if response ~= nil then tonumber(response.statusCode) else nil

	local addFailureParameters = {
		count = tostring(count),
		reason = responseCode ~= nil and byResponseCode[responseCode] or "unknown",
	}
	if responseCode ~= nil then
		addFailureParameters.errorCode = tostring(responseCode)
	end
	if statusCode ~= nil then
		addFailureParameters.httpStatus = tostring(statusCode)
	end
	return addFailureParameters
end

local function usePrivateInvitesPickerViewModel(data)
	local universeId = data.universeId

	local localization = useLocalization({
		addPlaytester = LocalizationStrings.PRIVATE_INVITES_ADD_PLAYTESTER,
		addPlaytesters = LocalizationStrings.PRIVATE_INVITES_ADD_PLAYTESTERS,
		allFriendsAdded = LocalizationStrings.PRIVATE_INVITES_ALL_FRIENDS_ADDED,
		friendsLoadError = LocalizationStrings.PRIVATE_INVITES_FRIENDS_LOAD_ERROR,
		noFriends = LocalizationStrings.PRIVATE_INVITES_NO_FRIENDS,
		searchPlaceholder = LocalizationStrings.PRIVATE_INVITES_SEARCH_PLACEHOLDER,
	})
	local addPlaytester = localization.addPlaytester
	local addPlaytesters = localization.addPlaytesters
	local allFriendsAdded = localization.allFriendsAdded
	local friendsLoadError = localization.friendsLoadError
	local noFriends = localization.noFriends
	local searchPlaceholder = localization.searchPlaceholder
	local onInvitesSent = data.onInvitesSent

	local hasAddError, setHasAddError = React.useState(false)

	local state, setState = React.useState({ userIds = {}, navigateOnDismiss = false })

	local ref = React.useRef(false)
	React.useEffect(function()
		if ref.current then
			return
		end
		ref.current = true
		sendBuildExperienceEvent("PLAYTEST_PICKER_IMPRESSION", { universeId = universeId })
	end, { universeId })
	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("invite-picker", { universeId = universeId })
	end

	local privatePlaytestersStore = getPrivatePlaytestersStore(false)
	local fetchInvitedPlayers = React.useMemo(function()
		return privatePlaytestersStore.getAndFetchInvitedPlayers(universeId)
	end, { privatePlaytestersStore, universeId })
	local signalState = SignalsReact.useSignalState(fetchInvitedPlayers.players)
	local signalState2 = SignalsReact.useSignalState(fetchInvitedPlayers.status)

	local selectionLimit =
		if signalState2 == "Ready" then math.max(0, privatePlaytestersStore.MAX_INVITES - #signalState) else 0

	local excludeUserIds = React.useMemo(function()
		local result = {}
		for _, key in signalState do
			result[key] = true
		end
		return result
	end, { signalState })

	local friendsStore = React.useMemo(function()
		return FriendsStore.get()
	end, {})
	local allFriends = React.useMemo(function()
		return friendsStore.GetAllFriends()
	end, { friendsStore })
	local allFriendsStatus = React.useMemo(function()
		return friendsStore.GetAllFriendsStatus()
	end, { friendsStore })
	local signalState3 = SignalsReact.useSignalState(allFriends)
	local signalState4 = SignalsReact.useSignalState(allFriendsStatus)

	local browseIds = React.useMemo(function()
		local result = {}
		if signalState3 ~= nil then
			for _, friend in signalState3.friends do
				local id = tonumber(friend.id)
				if id ~= nil then
					table.insert(result, id)
				end
			end
		end
		return result
	end, { signalState3 })
	local isNotReady = signalState4 == "NotReady"

	local loadMoreBrowse = React.useCallback(function()
		friendsStore.FetchMoreFriends()
	end, { friendsStore })

	local onSearch = React.useCallback(function(p: string, p2: string?)
		return searchFriendsAsync(p, p2, 20)
	end, {})

	local ref2 = if FFlagBuildExperiencePlaytesterAddTelemetry
		then React.useRef({
			searched = false,
			addAttempts = 0,
			addFailures = 0,
			addedCount = 0,
			dismissReported = false,
		})
		else nil

	local onSubmit = React.useCallback(function(list, p: string?)
		if FFlagBuildExperiencePlaytesterAddTelemetry and ref2 ~= nil then
			ref2.current.addAttempts += 1
		end

		return privatePlaytestersStore.sendInvites(universeId, list, p)
			:andThen(function(p)
				local added = p.added
				if FFlagBuildExperiencePlaytesterAddTelemetry and ref2 ~= nil then
					ref2.current.addedCount += #added
				end

				local rejected = p.rejected
				sendBuildExperienceEvent("PLAYTESTERS_ADDED", { universeId = universeId }, {
					count = tostring(#added),
					rejectedCount = if FFlagBuildExperiencePlaytesterAddTelemetry then tostring(#rejected) else nil,

					requestedCount = if FFlagBuildExperiencePlaytesterAddTelemetry then tostring(#list) else nil,
				})

				if #added == 0 then
					if #rejected > 0 then
						setState({ userIds = rejected, navigateOnDismiss = false })
					else
						onInvitesSent()
					end
					return
				end

				if #rejected > 0 then
					setState({ userIds = rejected, navigateOnDismiss = true })
				else
					onInvitesSent()
				end
			end)
			:catch(function(err)
				if FFlagBuildExperiencePlaytesterAddTelemetry and ref2 ~= nil then
					ref2.current.addFailures += 1
				end
				sendBuildExperienceEvent(
					"PLAYTESTERS_ADD_FAILED",
					{ universeId = universeId },
					if FFlagBuildExperiencePlaytesterAddTelemetry then getAddFailureParameters(err, #list) else {
						count = tostring(#list),
					}
				)
				Logger:warning("PrivateInvitesPicker: add playtesters failed for universe {}: {}", universeId, err)
				setHasAddError(true)
			end)
	end, { privatePlaytestersStore, universeId, onInvitesSent })

	local onDismissAddError = React.useCallback(function()
		setHasAddError(false)
	end, {})

	local onDismissRejectedInvite = React.useCallback(function()
		local navigateOnDismiss = state.navigateOnDismiss
		setState({ userIds = {}, navigateOnDismiss = false })
		if navigateOnDismiss then
			onInvitesSent()
		end
	end, { state, onInvitesSent })

	local result = React.useMemo(
		function()
			return {
				browseIds = browseIds,
				browseIsLoading = isNotReady,
				loadMoreBrowse = loadMoreBrowse,
				onSearch = onSearch,
				onSubmit = onSubmit,
				selectionLimit = selectionLimit,
				excludeUserIds = excludeUserIds,
			}
		end,
		{
			browseIds,
			isNotReady,
			loadMoreBrowse,
			onSearch,
			onSubmit,
			selectionLimit,
			excludeUserIds,
		}
	)

	local userPicker = useUserPicker(result)

	local hasStart =
		if FFlagBuildExperiencePlaytesterAddTelemetry then string.find(userPicker.searchText, "%S") ~= nil else nil

	if FFlagBuildExperiencePlaytesterAddTelemetry then
		React.useEffect(function()
			if ref2 ~= nil and hasStart then
				ref2.current.searched = true
			end
		end, { hasStart })
	end

	local onClose = data.onClose
	local selectedCount = userPicker.selectedCount
	local visibleCount = if FFlagBuildExperiencePlaytesterAddTelemetry then #userPicker.userIds else nil

	local v = if FFlagBuildExperiencePlaytesterAddTelemetry
		then React.useCallback(
			function()
				local current = if ref2 ~= nil then ref2.current else nil
				if current ~= nil and not current.dismissReported then
					current.dismissReported = true
					local availableCount = 0
					for _, browseId in browseIds do
						if not excludeUserIds[browseId] then
							availableCount += 1
						end
					end

					local emptyState = signalState4 == "Failed" and "load_error"
						or isNotReady and "loading"
						or signalState2 == "Failed" and "invited_load_error"
						or signalState2 ~= "Ready" and "invited_loading"
						or #browseIds == 0 and "no_friends"
						or availableCount == 0 and "all_added"
						or "none"

					sendBuildExperienceEvent("PLAYTEST_PICKER_DISMISSED", { universeId = universeId }, {
						friendsLoaded = tostring(#browseIds),
						availableCount = tostring(availableCount),
						invitedCount = tostring(#signalState),
						selectedCount = tostring(selectedCount),
						emptyState = emptyState,
						searched = current.searched and "true" or "false",

						searchActive = hasStart and "true" or "false",
						visibleCount = tostring(visibleCount),
						addAttempts = tostring(current.addAttempts),
						addFailures = tostring(current.addFailures),
						addedCount = tostring(current.addedCount),
					})
				end
				onClose()
			end,
			{
				browseIds,
				excludeUserIds,
				signalState4,
				isNotReady,
				signalState2,
				signalState,
				selectedCount,
				hasStart,
				visibleCount,
				universeId,
				onClose,
			}
		)
		else nil

	local isOpen, setIsOpen = React.useState(true)
	local onRequestClose = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local state2, setState2 = React.useState(nil)

	local scrollingFrameRef = React.useCallback(function(p)
		setState2(p)
	end, {})
	local loadMore = userPicker.loadMore
	React.useEffect(function()
		if state2 == nil then
			return
		end
		local state = state2
		local function maybeLoadMore() -- 1 equivalent call inferred from this helper
			local y = state.AbsoluteCanvasSize.Y - (state.CanvasPosition.Y + state.AbsoluteWindowSize.Y)
			if state.AbsoluteCanvasSize.Y > 0 and y <= 240 then
				loadMore()
			end
		end
		local canvasPositionChangedConnection = state:GetPropertyChangedSignal("CanvasPosition"):Connect(maybeLoadMore)
		local absoluteCanvasSizeChangedConnection = state:GetPropertyChangedSignal("AbsoluteCanvasSize")
			:Connect(maybeLoadMore)
		local absoluteWindowSizeChangedConnection = state:GetPropertyChangedSignal("AbsoluteWindowSize")
			:Connect(maybeLoadMore)
		maybeLoadMore() -- inferred equivalent call

		return function()
			canvasPositionChangedConnection:Disconnect()
			absoluteCanvasSizeChangedConnection:Disconnect()
			absoluteWindowSizeChangedConnection:Disconnect()
		end
	end, { state2, loadMore })

	return {
		isOpen = isOpen,
		onClose = if FFlagBuildExperiencePlaytesterAddTelemetry and v ~= nil then v else data.onClose,
		onRequestClose = onRequestClose,
		scrollingFrameRef = scrollingFrameRef,
		searchText = userPicker.searchText,
		setSearchText = userPicker.setSearchText,
		searchPlaceholder = searchPlaceholder,
		userIds = userPicker.userIds,
		isLoading = userPicker.isLoading,

		emptyText = if signalState4 == "Failed" then friendsLoadError
			elseif #browseIds > 0 then allFriendsAdded
			else noFriends,

		isSelected = userPicker.isSelected,
		canSelect = userPicker.canSelect,
		toggleSelected = userPicker.toggleSelected,
		hasSelection = userPicker.hasSelection,
		submit = userPicker.submit,
		isSubmitting = userPicker.isSubmitting,

		sendButtonText = if userPicker.selectedCount > 1 then addPlaytesters else addPlaytester,

		hasAddError = hasAddError,
		onDismissAddError = onDismissAddError,
		rejectedInviteUserIds = state.userIds,
		onDismissRejectedInvite = onDismissRejectedInvite,
		testId = data.testId,
	}
end

return usePrivateInvitesPickerViewModel