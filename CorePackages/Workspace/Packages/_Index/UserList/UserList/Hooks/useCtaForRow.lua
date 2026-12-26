local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local FFlagUserRowCtaAnalytics = require(parent.SharedFlags).FFlagUserRowCtaAnalytics
local Foundation = require(parent.Foundation)
local DataHydration = require(parent.DataHydration)
local RoactUtils = require(parent.RoactUtils)
local Enums = require(UserList.Common.Enums)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch
local FFlagUserListCtaAnalyticsEnabled = require(parent.SharedFlags).FFlagUserListCtaAnalyticsEnabled
local FFlagGameJoinCardSourceAttribution = require(parent.SharedFlags).FFlagGameJoinCardSourceAttribution
local FFlagUserListSurfaceExtensions = require(parent.SharedFlags).FFlagUserListSurfaceExtensions
local FFlagUserListCanonicalCtaAnalytics = require(UserList.Flags.FFlagUserListCanonicalCtaAnalytics)
local FFlagUserListViewCtaAnalytics = require(UserList.Flags.FFlagUserListViewCtaAnalytics)
local FFlagUserListRowViewCta = require(UserList.Flags.FFlagUserListRowViewCta)

local mapClientActionsToRowCta = if FFlagUserListRowViewCta then require(UserList.Cta.mapClientActionsToRowCta) else nil

local reportCtaActivated = require(UserList.Analytics.reportCtaActivated)
local reportViewCta = require(UserList.Analytics.reportViewCta)
local NavigationCommands = require(parent.RobloxAppNavigation).NavigationCommands
local AppPage = require(parent.RobloxAppEnums).AppPage

local DataStatus = DataHydration.DataStatus
local ButtonTypes = Enums.ButtonTypes
local ButtonVariant = Foundation.Enums.ButtonVariant

local mapServerActionsToRowCta = require(UserList.Cta.mapServerActionsToRowCta)
local Types = require(UserList.Common.Types)

local v = { primaryCta = nil, secondaryCta = nil, isLoading = true }

local function buildJoinCta(primaryCta, p, onActivated) -- 1 equivalent call inferred from this helper
	local clone = table.clone(primaryCta)
	clone.onActivated = onActivated
	clone.isDisabled = not p.isInExperience
	clone.isLoading = p.isLoading
	return clone
end

local function useCtaForRow(p, p2: string?, p3, p4: string, data, p5, p6: number?)
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()

	local callback = React.useCallback(function(userId: string, p)
		local v = {
			name = AppPage.GameJoinCard,
			userId = userId,
			joinSource = if FFlagGameJoinCardSourceAttribution then p else nil,
		}
		if FFlagSignalsNavP3Dispatch then
			NavigationCommands.down(NavigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch })

	local callback2 = React.useCallback(function()
		local v = {
			name = AppPage.ProfilePlatform,
			detail = p4,
			extraProps = { profileType = Enums.EntityType.User },
		}
		if FFlagSignalsNavP3Dispatch then
			NavigationCommands.down(NavigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch, p4 })

	return React.useMemo(
		function()
			if data and data.showSelfProfileCta and p4 == localUserId then
				local onActivated = callback2
				if FFlagUserListViewCtaAnalytics and not FFlagUserRowCtaAnalytics then
					local analytics = data.analytics
					onActivated = function()
						reportViewCta(analytics)
						callback2()
					end
				end
				return {
					isSelfProfileCta = if FFlagUserRowCtaAnalytics then true else nil,
					primaryCta = {
						type = ButtonTypes.View,
						onActivated = onActivated,
						variant = ButtonVariant.Standard,
						minWidth = data.primaryCtaMinWidth,
						maxWidth = data.primaryCtaMaxWidth,
					},
					secondaryCta = nil,
				}
			end

			if FFlagUserListRowViewCta then
				local mappedClientActions = mapClientActionsToRowCta(
					p3,
					p4,
					p4 == localUserId,
					data,
					if FFlagUserListCanonicalCtaAnalytics then p6 else nil
				)
				if mappedClientActions ~= nil then
					return mappedClientActions
				end
			end

			if p2 == nil or p2 == DataStatus.NotReady then
				return v
			end

			local mappedServerActions = mapServerActionsToRowCta(
				p,
				p3,
				p4,
				data,
				if FFlagUserListCanonicalCtaAnalytics then p6 else nil
			)
			local primaryCta = mappedServerActions.primaryCta

			if primaryCta and primaryCta.type == ButtonTypes.Join and p5 then
				return {
					primaryCta = buildJoinCta(primaryCta, p5, function() -- inferred equivalent call
						if FFlagUserListCtaAnalyticsEnabled and not FFlagUserRowCtaAnalytics then
							local onCtaActivated = if data then data.onCtaActivated else nil
							if onCtaActivated ~= nil then
								onCtaActivated({ buttonType = ButtonTypes.Join, userId = p4 })
							end
						end
						local analytics = if data then data.analytics else nil
						if FFlagUserListCanonicalCtaAnalytics and not FFlagUserRowCtaAnalytics then
							reportCtaActivated(analytics, ButtonTypes.Join, p4, p6)
						end
						if FFlagUserListSurfaceExtensions and data and data.join then
							data.join.onActivated(p4)
							return
						end
						callback(p4, if FFlagGameJoinCardSourceAttribution then analytics else nil)
					end),
					secondaryCta = mappedServerActions.secondaryCta,
				}
			end

			return mappedServerActions
		end,
		{
			p,
			p2,
			p3,
			p4,
			data,
			p5,
			callback,
			localUserId,
			callback2,
			if FFlagUserListCanonicalCtaAnalytics then p6 else nil,
		}
	)
end

return useCtaForRow