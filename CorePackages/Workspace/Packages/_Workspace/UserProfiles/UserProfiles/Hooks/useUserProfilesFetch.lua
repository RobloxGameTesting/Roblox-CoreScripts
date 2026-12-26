local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local setupFireDiag = require(UserProfiles.Analytics.setupFireDiag)
local EventNames = require(UserProfiles.Analytics.EventNames)
local UserProfilesAnalytics = require(UserProfiles.Analytics.UserProfilesAnalytics)
local SocialCommon = require(parent.SocialCommon)

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local config = LuaSocialLibrariesDeps.SocialLibraries.config({})
local getDeepValue = config.Dictionary.getDeepValue

local useApolloAutoRetry = SocialCommon.Hooks.useApolloAutoRetry

local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local useEffectOnMount = RoactUtils.Hooks.useEffectOnMount

local ApolloClient = require(parent.ApolloClient)
local useQuery = ApolloClient.useQuery

local defineFastFlag = game:DefineFastFlag("UserProfilesEnableRetries", false)
local FFlagUserProfilesLogCancelledRequests = require(UserProfiles.Flags.FFlagUserProfilesLogCancelledRequests)
local FFlagUserProfilesLogErrorCodes = require(UserProfiles.Flags.FFlagUserProfilesLogErrorCodes)
local defineFastInt = game:DefineFastInt("UserProfileDefaultRetryCount", 2)

local function useUserProfilesFetch(params)
	local userIds = React.useMemo(function()
		return Cryo.List.filter(params.userIds, function(userId)
			return tonumber(userId) ~= nil
		end)
	end, { params.userIds })

	local skip = #userIds == 0
	local query = useQuery(params.query, {
		errorPolicy = "all",
		skip = skip or params.skip,
		variables = { userIds = userIds },
	})

	local currentQuery = query
	if defineFastFlag then
		currentQuery = useApolloAutoRetry(query, {
			retryCount = if params.overrideRetryCount then params.overrideRetryCount else defineFastInt,
		})
	end

	local ref = React.useRef(currentQuery.loading or currentQuery.isRetrying)
	if FFlagUserProfilesLogCancelledRequests then
		ref.current = currentQuery.loading or currentQuery.isRetrying
	end

	local fn = React.useMemo(function()
		return setupFireDiag({
			analytics = { Diag = UserProfilesAnalytics.Diag },
		})
	end, {})

	local ref2 = React.useRef(DateTime.now())

	useEffectOnMount(function()
		ref2.current = DateTime.now()
		fn(EventNames.UserProfilesRequestBegin)
	end)

	if defineFastFlag then
		useEffectOnce(function()
			if ref2.current then
				local elapsed = DateTime.now().UnixTimestampMillis - ref2.current.UnixTimestampMillis
				fn(EventNames.UserProfilesRequestFail)
				UserProfilesAnalytics.Diag:reportStats(EventNames.UserProfilesRequestFailDuration, elapsed)

				if FFlagUserProfilesLogErrorCodes then
					local deepValue = getDeepValue(currentQuery, "error.graphQLErrors")
					if deepValue then
						local v = deepValue[1] or {}
						local deepValue2 = getDeepValue(v, "extensions.status")

						fn(EventNames.UserProfilesErrorCode, { status = deepValue2 })
					end
				end
			end
		end, currentQuery.error)

		useEffectOnce(
			function()
				if ref2.current then
					local elapsed = DateTime.now().UnixTimestampMillis - ref2.current.UnixTimestampMillis
					if currentQuery.data and currentQuery.retryCount == 0 then
						fn(EventNames.UserProfilesRequestSuccess)
						UserProfilesAnalytics.Diag:reportStats(
							EventNames.UserProfilesRequestSuccessDuration,
							elapsed
						)
					elseif currentQuery.data then
						fn(EventNames.UserProfilesRequestSuccessAfterRetry)
						UserProfilesAnalytics.Diag:reportStats(
							EventNames.UserProfilesRequestSuccessAfterRetry,
							elapsed
						)
					else
						fn(EventNames.UserProfilesRequestFailAfterRetry)
						UserProfilesAnalytics.Diag:reportStats(
							EventNames.UserProfilesRequestFailAfterRetryDuration,
							elapsed
						)

						if FFlagUserProfilesLogErrorCodes then
							local deepValue = getDeepValue(currentQuery, "error.graphQLErrors")
							if deepValue then
								local v = deepValue[1] or {}
								local deepValue2 = getDeepValue(v, "extensions.status")

								fn(EventNames.UserProfilesErrorCode, { status = deepValue2 })
							end
						end
					end
				end
			end,
			if FFlagUserProfilesLogCancelledRequests then not ref.current else currentQuery.loading == false and currentQuery.isRetrying == false
		)
	end

	if FFlagUserProfilesLogCancelledRequests then
		React.useEffect(function()
			return function()
				if ref.current then
					fn(EventNames.UserProfilesUnmountEarly)
				end
			end
		end, {})
	end

	return currentQuery
end

return useUserProfilesFetch