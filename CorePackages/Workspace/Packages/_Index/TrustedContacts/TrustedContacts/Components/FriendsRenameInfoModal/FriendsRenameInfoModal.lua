local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local PeekView = require(parent.PeekView)
local peekView = PeekView.PeekView
local PeekViewState = PeekView.PeekViewState

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local InputLabel = Foundation.InputLabel
local InputLabelSize = Foundation.Enums.InputLabelSize

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput

local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local Analytics = require(script.Parent.Parent.Parent.Analytics)
local useTCAnalytics = Analytics.useTCAnalytics
local EventNames = Analytics.EventNames

local defineFastFlag = game:DefineFastFlag("FriendsRenameModalUnboldText", false)

local function FriendsRenameInfoModal()
	local preferredInput = usePreferredInput()
	local dispatch = useDispatch()
	local screenSize = useScreenSize()
	local navigation = useNavigation()

	local fireAnalyticsEvent = useTCAnalytics().fireAnalyticsEvent

	React.useEffect(function()
		fireAnalyticsEvent(EventNames.FriendsRenameInfoModalSeen)
	end, {})

	local alignxcenter = preferredInput ~= Responsive.Input.Touch

	local localization = useLocalization({
		gotIt = "Feature.Avatar.Action.GotIt",
		learnMore = "Feature.Chat.Action.LearnMore",
		introducingConnections = "Feature.Friends.Label.IntroducingConnections",
		renameInfoText = "Feature.Friends.Label.RenameInfoText",
	})

	local onActivated = React.useCallback(function()
		navigation.pop()
	end, { navigation })

	local viewStateChanged = React.useCallback(function(p, _)
		if p == PeekViewState.Closed or p == PeekViewState.Hidden then
			navigation.goBack()
		end
	end, { navigation })

	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local onActivated2 = React.useCallback(function()
		fireAnalyticsEvent(EventNames.FriendsRenameLearnMoreClicked)
		local v = {
			name = AppPage.GenericWebPage,
			detail = "https://en.help.roblox.com/hc/en-us/articles/37725513985812",
			extraProps = { title = "" },
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v, nil))
		end
	end, { dispatch })

	local introducingConnections = localization.introducingConnections
	local title = React.useMemo(function()
		return React.createElement(Text, {
			LayoutOrder = 1,
			tag = "auto-y size-full-0 text-align-x-left text-wrap text-heading-small",
			Text = introducingConnections,
		})
	end, { introducingConnections })

	local middleContent = React.useCallback(function()
		return React.createElement(View, {
			tag = "col size-full-0 auto-y gap-small padding-0",
			["align-x-left"] = not alignxcenter,
			["align-x-center"] = alignxcenter,
			LayoutOrder = 2,
		}, {
			BodyText = React.createElement(if defineFastFlag then Text else InputLabel, {
				LayoutOrder = 1,
				tag = defineFastFlag and "auto-y size-full-0 text-wrap grow text-align-x-left"
					or "auto-y size-full-0 text-wrap grow",
				RichText = true,

				size = if defineFastFlag then nil else InputLabelSize.Large,
				Text = localization.renameInfoText,
			}),
			LearnMoreWebLink = appPolicy and React.createElement(if defineFastFlag then Text else InputLabel, {
				LayoutOrder = 2,
				tag = defineFastFlag and "auto-y size-full-0 text-align-x-left" or "auto-y size-full-0",
				RichText = true,

				Text = `<u>{localization.learnMore}</u>`,
				size = if defineFastFlag then nil else InputLabelSize.Large,
				onActivated = onActivated2,
			}),
		})
	end, { onActivated2, localization, alignxcenter })

	if alignxcenter then
		return (React.createElement(InteractiveAlert, {
			richText = true,
			screenSize = screenSize,
			title = introducingConnections,
			middleContent = middleContent,
			buttonStackInfo = {
				buttons = {
					{
						buttonType = ButtonType.Secondary,
						props = {
							onActivated = onActivated,
							text = localization.gotIt,
						},
					},
				},
			},
		}))
	end
	return (React.createElement(peekView, {
		briefViewContentHeight = UDim.new(0, 0),
		hasScrim = true,
		mountAsFullView = true,
		returnToFullView = true,
		showDraggerInClosedState = false,
		thumbstickScrollEnabled = true,
		viewStateChanged = viewStateChanged,
	}, {
		Contents = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y gap-small padding-xxlarge align-x-left" },
			{
				Title = title,
				TextContent = middleContent(),
			}
		),
	}))
end

return FriendsRenameInfoModal