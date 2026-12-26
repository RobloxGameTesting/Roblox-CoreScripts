local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local FFlagUserProfilePlatformProfile = require(parent.SharedFlags).FFlagUserProfilePlatformProfile

local SocialStopwatch = require(parent.SocialStopwatch)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local RoactUtils = require(parent.RoactUtils)

local dependencies = require(Package.dependencies)
local SetAliasModal = require(script.Parent.SetAliasModal)
local Constants = require(Package.Common.Constants)

local Analytics = require(Package.Analytics)
local EventNames = Analytics.EventNames
local useAnalytics = Analytics.useAnalytics

local LoadingStages = SocialLuaAnalytics.Analytics.Enums.LoadingStages
local React = dependencies.React
local NetworkingAliases = dependencies.NetworkingAliases
local SocialLibraries = dependencies.SocialLibraries
local getDeepValue = SocialLibraries.Dictionary.getDeepValue
local useSelector = dependencies.Hooks.useSelector
local useDispatch = dependencies.Hooks.useDispatch
local useEffectOnMount = dependencies.Hooks.useEffectOnMount
local useUserProfilesFetch = dependencies.UserProfiles.Hooks.useUserProfilesFetch

local namesByUserIds = if FFlagUserProfilePlatformProfile
	then dependencies.UserProfiles.Queries.userProfilesBasicNamesByUserIds
	else dependencies.UserProfiles.Queries.userProfilesAllNamesByUserIds
local writeNamesQuery = dependencies.UserProfiles.Mutations.writeNamesQuery
local useEffectOnce = RoactUtils.Hooks.useEffectOnce

local _ = {
	Moderated = "Moderated",
	Success = "Success",
}

local function SetAliasModalContainer(p)
	local dispatch = useDispatch()

	local param = p.navigation.getParam(Constants.PROFILE_USER_ID)
	local hasSaveAliasError, setHasSaveAliasError = React.useState(false)
	local userProfilesFetch = useUserProfilesFetch({
		userIds = { param },
		query = namesByUserIds,
	})
	local analytics = useAnalytics()
	local screenSize = useSelector(function(p)
		return p.ScreenSize
	end)

	local deepValue = getDeepValue(userProfilesFetch, "data.userProfiles") or {}
	local v = deepValue[1] or {}

	local deepValue2 = getDeepValue(v, "names.alias")
	local deepValue3 = getDeepValue(v, "names.displayName")

	useEffectOnMount(function()
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.CustomizeNameModalOpened)
		end
	end)

	React.useEffect(function()
		local result = SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CustomizeNameOpened)
		analytics.fireAnalyticsEvent(EventNames.CustomizeNameLoadingStage, {
			status = LoadingStages.Fetching,
			statValue = result and result.timeElapsed,
		})

		return function()
			SocialStopwatch.Stopwatch.stop(SocialStopwatch.Events.CustomizeNameOpened)
		end
	end, {})

	useEffectOnce(function()
		local result = SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.CustomizeNameOpened)
		analytics.fireAnalyticsEvent(EventNames.CustomizeNameLoadingStage, {
			status = if userProfilesFetch.data then LoadingStages.Done else LoadingStages.Failed,
			statValue = result and result.timeElapsed,
		})
	end, userProfilesFetch.data or userProfilesFetch.error)

	local function cancelOnActivated() -- 1 equivalent call inferred from this helper
		p.navigation.pop()
	end

	local function saveOnActivated(alias: string)
		return dispatch(NetworkingAliases.SetUserTag.API(param, alias)):andThen(function(p)
			if getDeepValue(p, "responseBody.status") == "Moderated" then
				setHasSaveAliasError(true)
				if analytics then
					analytics.fireAnalyticsEvent(EventNames.CustomizeNameSaveAttemptInvalidInput, {
						alias = alias,
					})
				end
				return
			end

			if analytics then
				analytics.fireAnalyticsEvent(EventNames.CustomizeNameSaved, { alias = alias })
			end

			writeNamesQuery({
				client = userProfilesFetch.client,
				query = namesByUserIds,
				userId = param,
				names = {
					alias = alias,
					contactName = getDeepValue(v, "names.contactName"),
					displayName = getDeepValue(v, "names.displayName"),
					username = getDeepValue(v, "names.username"),
				},
			})

			cancelOnActivated() -- inferred equivalent call
		end)
	end

	local function onTextChanged()
		if hasSaveAliasError then
			setHasSaveAliasError(false)
		end
	end

	return React.createElement(SetAliasModal, {
		screenSize = screenSize,
		alias = deepValue2,
		displayName = deepValue3,
		cancelOnActivated = cancelOnActivated,
		saveOnActivated = saveOnActivated,
		hasSaveAliasError = hasSaveAliasError,
		onTextChanged = onTextChanged,
		isLoading = userProfilesFetch.loading,
	})
end

return SetAliasModalContainer