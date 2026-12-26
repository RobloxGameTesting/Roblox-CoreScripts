local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local FeedTypes = require(script.Parent.FeedTypes)
local FeedMessageView = require(script.Parent.FeedMessageView)
local FFlagMomentsContextualMenuFocusNavigation = require(Moments.Flags.FFlagMomentsContextualMenuFocusNavigation)
local FFlagMomentsFeedErrorStateRedesign = require(Moments.Flags.FFlagMomentsFeedErrorStateRedesign)
local FFlagMomentsParentTimeLimit = MomentsCommon.Flags.FFlagMomentsParentTimeLimit

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName

local options = {
	somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
	retryLabel = "Feature.Moments.Action.Retry",
}

local options2 = {
	failedTitle = "Feature.Moments.Label.FeedFailedToLoad",
	failedMessage = "Feature.Moments.Label.Error",
}

local v = { retryLabel = "Feature.Moments.Action.Retry" }

local function CenteredOverlay(props)
	return React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
		isFocusable = if FFlagMomentsContextualMenuFocusNavigation then props.isFocusable else nil,
		isAutoFocusRoot = true,
		frameProps = if props.zIndex ~= nil then { ZIndex = props.zIndex } else nil,
	}, {
		Content = React.createElement(
			View,
			{ tag = "col align-x-center align-y-center gap-medium size-full padding-xlarge bg-surface-0" },
			props.children
		),
	})
end

local function FeedErrorMessage(props)
	local tokens = useTokens()
	local localization = useLocalization(options)
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local title = "Moments couldn't load"
	if localizationRoact ~= nil then
		local success, result = pcall(function()
			return localizationRoact:Format("Feature.Moments.Label.FeedCouldNotLoad")
		end)
		if
			success
			and typeof(result) == "string"
			and result ~= ""
			and result ~= "Feature.Moments.Label.FeedCouldNotLoad"
		then
			title = result
		end
	end

	return React.createElement(FeedMessageView, {
		iconName = IconName.TriangleExclamation,
		iconSize = tokens.Size.Size_1600,
		tilted = false,
		title = title,
		description = localization.somethingWentWrong,
		primaryAction = {
			text = localization.retryLabel,
			onActivated = props.onRetry,
			testId = "--moments-feed-error--retry",
		},
		testId = "--moments-feed-error",
	})
end

local function LegacyFailedMessage()
	local localization = useLocalization(options2)

	return React.createElement(React.Fragment, nil, {
		Title = React.createElement(Text, {
			LayoutOrder = 1,
			tag = "size-full-0 auto-y text-heading-medium text-wrap text-align-x-center content-emphasis",
			Text = localization.failedTitle,
		}),
		Description = React.createElement(Text, {
			LayoutOrder = 2,
			tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
			Text = localization.failedMessage,
		}),
	})
end

local function LoadMoreRetryOverlay(props)
	local localization = useLocalization(v)

	return React.createElement(View, {
		tag = "col align-x-center align-y-bottom size-full padding-large",
		ZIndex = props.zIndex,
	}, {
		RetryButton = React.createElement(Button, {
			onActivated = props.onRetry,
			size = Foundation.Enums.InputSize.Small,
			text = localization.retryLabel,
			variant = Foundation.Enums.ButtonVariant.Standard,
		}),
	})
end

local function FeedStateView(props)
	local status = props.status

	if FFlagMomentsFeedErrorStateRedesign and status == "Failed" then
		return React.createElement(CenteredOverlay, { zIndex = props.zIndex, isFocusable = props.active }, {
			Message = React.createElement(FeedErrorMessage, { onRetry = props.onRetry }),
		})
	end
	if status == "Failed" then
		return React.createElement(CenteredOverlay, { zIndex = props.zIndex, isFocusable = props.active }, {
			Message = React.createElement(LegacyFailedMessage),
		})
	end
	if status == "Empty" and props.emptyState ~= nil then
		return React.createElement(CenteredOverlay, { zIndex = props.zIndex, isFocusable = props.active }, {
			EmptyState = props.emptyState,
		})
	end
	if status == "Empty" then
		return React.createElement(CenteredOverlay, { zIndex = props.zIndex, isFocusable = props.active }, {
			Message = React.createElement(Text, {
				LayoutOrder = 1,
				tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-emphasis",
				Text = "No moments yet",
			}),
			Cta = props.emptyContent,
		})
	end
	if FFlagMomentsParentTimeLimit and status == "LimitReached" then
		return React.createElement(View, {
			tag = "col align-x-center align-y-center gap-medium size-full padding-xlarge bg-surface-0",
			ZIndex = props.zIndex,
		}, {
			TimeLimit = React.createElement(require(script.Parent.Items.TimeLimit.MomentsTimeLimitContainer)),
		})
	end
	if props.loadMoreFailed then
		return React.createElement(LoadMoreRetryOverlay, {
			onRetry = props.onRetry,
			zIndex = props.zIndex,
		})
	end

	return nil
end

return FeedStateView