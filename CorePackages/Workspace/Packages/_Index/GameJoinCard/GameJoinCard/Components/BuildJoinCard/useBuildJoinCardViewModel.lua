local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SocialCommon = require(parent.SocialCommon)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local goToBuild = require(parent.BuildExperiencePlaytestLaunch.goToBuild)
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction
local AppGuiService = require(parent.RoactServiceTags).AppGuiService
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local FFlagSocialCarouselBuildPresence = require(parent.SharedFlags).FFlagSocialCarouselBuildPresence
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local AnalyticsConstants = require(GameJoinCard.Analytics.AnalyticsConstants)
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)

local Types = require(GameJoinCard.Components.Actions.Types)
local TextKeys = require(GameJoinCard.Components.Actions.TextKeys)
local ViewProfileLink = require(GameJoinCard.Components.Actions.ViewProfileLink)
local Types2 = require(script.Parent.Types)

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local AppPage = RobloxAppEnums.AppPage
local NotificationType = RobloxAppEnums.NotificationType
local ChatEntryPointNames = SocialCommon.Enums.ChatEntryPointNames
local EnteredChatFromEntryPoint = SocialCommon.Actions.EnteredChatFromEntryPoint

local udim = UDim.new(1, 0)
local GameJoinCardButtonAction = AnalyticsConstants.GameJoinCardButtonAction

local function logBuildCardButton(p: number, friendId: string) -- 3 equivalent calls inferred from this helper
	useGameJoinCardAnalytics.logGameJoinCardButtonEvent(p, {
		friendId = friendId,
		cardType = if FFlagSocialCarouselBuildPresence then AnalyticsConstants.JoinCardType.Build else nil,
	})
end

local function renderViewProfileLink(p, layoutOrder: number)
	return React.createElement(ViewProfileLink, {
		text = p.text,
		onActivated = p.onActivated,
		LayoutOrder = layoutOrder,
		testId = FFlagLuaAppAddTestIdsForArrow and "--build-join-card-action-ViewProfile" or nil,
	})
end

local function useBuildJoinCardViewModel(data)
	local userId = data.userId
	local navigation = useNavigation()
	local roactService = useRoactService(AppGuiService)
	local dispatch = if FFlagSocialCarouselBuildPresence then useDispatch() else nil
	local appPolicy = useAppPolicy(function(p)
		return p.getCanUsePlatformChat()
	end)
	local localization = useLocalization({
		createInBuild = "Feature.Profile.Action.CreateInBuild",
		chat = TextKeys[userCtaAction.Chat],
		viewProfile = TextKeys[userCtaAction.ViewProfile],
	})

	local fn = if FFlagEnableSplitPane then navigation.push else navigation.navigate
	local v = {
		id = userCtaAction.GoToBuild,
		text = localization.createInBuild,
		variant = ButtonVariant.Emphasis,
		inputSize = InputSize.Medium,
		width = udim,
		keepOpenOnActivate = true,

		onActivated = function()
			logBuildCardButton(GameJoinCardButtonAction.CreateInBuild, userId) -- inferred equivalent call
			data.onClose()
			goToBuild(false, navigation)
		end,
	}
	local action = {
		id = userCtaAction.Chat,
		text = localization.chat,
		variant = ButtonVariant.Standard,
		inputSize = InputSize.Medium,
		width = udim,
		keepOpenOnActivate = data.keepsOpenOnNavigation,
		onActivated = function()
			logBuildCardButton(GameJoinCardButtonAction.Chat, userId) -- inferred equivalent call
			if FFlagSocialCarouselBuildPresence then
				dispatch(EnteredChatFromEntryPoint(ChatEntryPointNames.BuildJoinCard))
			end
			roactService:BroadcastNotification(userId, NotificationType.LAUNCH_CONVERSATION)
		end,
	}
	local action2 = {
		id = userCtaAction.ViewProfile,
		text = localization.viewProfile,
		keepOpenOnActivate = data.keepsOpenOnNavigation,
		render = renderViewProfileLink,
		onActivated = function()
			logBuildCardButton(GameJoinCardButtonAction.OpenProfileFromViewProfile, userId) -- inferred equivalent call
			fn(AppPage.ProfilePlatform, { detail = userId })
		end,
	}

	local actions = { v }
	if appPolicy then
		table.insert(actions, action)
	end
	table.insert(actions, action2)

	return { actions = actions }
end

return useBuildJoinCardViewModel