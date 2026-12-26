local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local useScreenSize = require(parent.RobloxAppHooks).useScreenSize
local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local Foundation = require(parent.Foundation)
local Skeleton = Foundation.Skeleton

local Text = Foundation.Text
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local AmpApiProvider = require(parent.AmpUpsell).AmpApiProvider
local accessResponseEnum = require(parent.AmpUpsell).AmpEnums.AccessResponseEnum

local Analytics = require(script.Parent.Parent.Parent.Analytics)
local useTCAnalytics = Analytics.useTCAnalytics
local EventNames = Analytics.EventNames

local FStringCanAccessTrustedContactsAmpNameSpace = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpNameSpace
local FStringIsVerified18PlusAmpFeature = require(parent.SharedFlags).FStringIsVerified18PlusAmpFeature

local function TextWithIcon(props)
	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, props.iconPadding),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Icon = React.createElement(Icon, {
			name = props.icon,
			size = IconSize.Small,
			LayoutOrder = 1,
		}),
		Text = React.createElement(Text, {
			tag = "auto-y grow size-full-0 text-align-x-left text-wrap",
			Text = props.text,
			LayoutOrder = 2,
		}),
	})
end

local function TrustedContactsEducationModal(_)
	local screenSize = useScreenSize()
	local navigation = useNavigation()
	local tokens = useTokens()

	local state, setState = React.useState(accessResponseEnum.Pending)
	React.useEffect(function()
		local upsellFeatureAccess = AmpApiProvider.upsellFeatureAccess(
			FStringIsVerified18PlusAmpFeature,
			{},
			FStringCanAccessTrustedContactsAmpNameSpace
		)
		setState(upsellFeatureAccess.access)
	end, {})

	local fireAnalyticsEvent = useTCAnalytics().fireAnalyticsEvent

	React.useEffect(function()
		fireAnalyticsEvent(EventNames.TCEducationModalSeen)
	end, {})

	local onCloseClicked = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TCEducationCloseClicked)
		navigation.pop()
	end, { navigation })

	local onActivated = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TCEducationGotItClicked)
		navigation.pop()
	end, { navigation })

	local onActivated2 = React.useCallback(function()
		fireAnalyticsEvent(EventNames.TCEducationManageConnectionsClicked)
		navigation.navigate(AppPage.CoHubMyConnections)
	end, { navigation })

	local localization = useLocalization({
		title = "Feature.Friends.TCEducation.Title",
		textIntro = "Feature.Friends.TFEducation.Modal.TextIntro",
		textIntro18Plus = "Feature.Friends.TFEducation.Modal.TextIntro.EighteenPlus",
		textChatWithoutFilters = "Feature.Friends.TCFeature.ChatWithoutFilters",
		textPartyVoice = "Feature.Friends.TCFeature.PartyVoice",
		textAndMore = "Feature.Friends.TCFeature.AndMore",
		textOutro = "Feature.Friends.TFEducation.Modal.TextOutro",
		textOutro18Plus = "Feature.Friends.TFEducation.Modal.TextOutro.EighteenPlus",
		buttonManage = "Feature.Avatar.Heading.Manage",
		buttonGotIt = "Feature.Friends.Button.GotIt",
	})

	return React.createElement(PartialPageModal, {
		title = localization.title,
		screenSize = screenSize,
		onCloseClicked = onCloseClicked,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = onActivated,
						text = localization.buttonGotIt,
					},
				},
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onActivated2,
						text = localization.buttonManage,
					},
				},
			},
			forcedFillDirection = Enum.FillDirection.Horizontal,
		},
	}, {
		ViewContainer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			TextContainer = React.createElement("Frame", {
				LayoutOrder = 2,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, tokens.Padding.Large),
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				OuterPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, tokens.Padding.Medium),
					PaddingBottom = UDim.new(0, tokens.Padding.Large),
				}),
				ConnectTextIntro = if state == accessResponseEnum.Pending
					then React.createElement(Skeleton, {
						Size = UDim2.new(1, 0, 0, 30),
						LayoutOrder = 1,
					})
					else React.createElement(Text, {
						LayoutOrder = 1,
						tag = "auto-y grow size-full-0 text-align-x-left text-wrap",
						Text = if state == accessResponseEnum.Granted
							then localization.textIntro18Plus
							else localization.textIntro,
					}),
				ConnectOptionText1 = React.createElement(TextWithIcon, {
					layoutOrder = 2,
					icon = "icons/menu/platformChatOff_small",
					text = localization.textChatWithoutFilters,
					iconPadding = tokens.Padding.Medium,
				}),
				ConnectOptionText2 = React.createElement(TextWithIcon, {
					layoutOrder = 3,
					icon = "icons/controls/microphone_small",
					text = localization.textPartyVoice,
					iconPadding = tokens.Padding.Medium,
				}),
				ConnectOptionText3 = React.createElement(TextWithIcon, {
					layoutOrder = 4,
					icon = "icons/actions/edit/add_small",
					text = localization.textAndMore,
					iconPadding = tokens.Padding.Medium,
				}),
				ConnectTextOutro = if state == accessResponseEnum.Pending
					then React.createElement(Skeleton, {
						Size = UDim2.new(1, 0, 0, 60),
						LayoutOrder = 5,
					})
					else React.createElement(Text, {
						LayoutOrder = 5,
						tag = "auto-y grow size-full-0 text-align-x-left text-wrap",
						Text = if state == accessResponseEnum.Granted
							then localization.textOutro18Plus
							else localization.textOutro,
					}),
			}),
		}),
	})
end

return TrustedContactsEducationModal