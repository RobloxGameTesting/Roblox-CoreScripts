local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Localization = require(parent.Localization)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local contexts = require(parent.SocialLuaAnalytics).Analytics.Enums.Contexts
local ProfileShareLinks = require(parent.ProfileShareLinks)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useProfileShareLink = ProfileShareLinks.Hooks.useProfileShareLink
local ProfileSharePolicyEnum = ProfileShareLinks.Enums.ProfileSharePolicyEnum
local RoactUtils = require(parent.RoactUtils)
local useCloseWithBackButton = require(parent.AppBlox).useCloseWithBackButton

local Button = UIBlox.App.Button.Button
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView

local Images = UIBlox.App.ImageSet.Images

local Foundation = require(parent.Foundation)
local InputLabel = Foundation.InputLabel
local InputLabelSize = Foundation.Enums.InputLabelSize

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local ProfileQRCodeTopElements = require(ProfileQRCode.Components.ProfileQRCodeTopElements)
local QRCodeView = require(ProfileQRCode.Components.QRCodeView)
local TextKeys = require(ProfileQRCode.Common.TextKeys)
local SocialCommon = require(parent.SocialCommon)
local useIsWideMode = SocialCommon.Hooks.useIsWideMode

local useLocalization = Localization.Hooks.useLocalization
local useStyle = UIBlox.Core.Style.useStyle
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local white = Color3.new(1, 1, 1)

local FFlagProfileQRCodeFixFocusNavigation = require(ProfileQRCode.Flags.FFlagProfileQRCodeFixFocusNavigation)
local FFlagProfileQRCodeGamepadBackFix = require(ProfileQRCode.Flags.FFlagProfileQRCodeGamepadBackFix)
local FFlagQRCodeCopyUpdates = require(parent.SharedFlags).FFlagQRCodeCopyUpdates
local FFlagQRCodePageVisualRefresh = require(parent.SharedFlags).FFlagQRCodePageVisualRefresh
local FStringCanAccessTrustedContactsAmpFeature = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpFeature
local FFlagTCPolicyCheckRedirect = require(parent.SharedFlags).FFlagTCPolicyCheckRedirect
local FStringIsUserInTcEligibleCountryAmpFeature = require(parent.SharedFlags).FStringIsUserInTcEligibleCountryAmpFeature
local FStringCanAccessTrustedContactsAmpNameSpace = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpNameSpace
local AmpApiProvider = require(parent.AmpUpsell).AmpApiProvider
local AmpEnums = require(parent.AmpUpsell).AmpEnums

local function ProfileQRCodePage(props)
	local dispatch = useDispatch()

	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local localization = useLocalization({
		description = TextKeys.ScanQRText,
		descriptionTrustedFriends = TextKeys.TrustedFriendsDescription,
		shareProfileLink = TextKeys.ShareProfileLink,
		copyProfileLink = TextKeys.CopyProfileLink,
		learnMore = "Feature.Chat.Action.LearnMore",
	})

	local onActivated = React.useCallback(function()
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

	local isSmallScreen, setIsSmallScreen = React.useState(false)
	local ref = if FFlagProfileQRCodeFixFocusNavigation then React.useRef(nil) else nil
	local isWideMode = useIsWideMode()
	local style = useStyle()
	local lastInputMode = if FFlagProfileQRCodeFixFocusNavigation then useLastInputMode() else nil
	local focusGuiObject = if FFlagProfileQRCodeFixFocusNavigation then useFocusGuiObject() else nil
	local ref2 = if FFlagProfileQRCodeGamepadBackFix then useCloseWithBackButton(nil, props.onClose) else nil

	local profileShareLink = useProfileShareLink({ context = contexts.ProfileQRCode })
	local hasLoaded = profileShareLink.policy ~= ProfileSharePolicyEnum.Disabled and profileShareLink.hasLoaded

	local profileLink, icon
	if profileShareLink.policy == ProfileSharePolicyEnum.Share then
		profileLink = localization.shareProfileLink
		icon = Images["icons/actions/share"]
	elseif profileShareLink.policy == ProfileSharePolicyEnum.Copy then
		profileLink = localization.copyProfileLink
		icon = Images["icons/menu/link"]
	end

	if FFlagProfileQRCodeFixFocusNavigation then
		React.useEffect(function()
			if focusGuiObject and ref and ref.current and lastInputMode == "Focus" then
				focusGuiObject(ref.current)
			end
		end, {})
	end

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	if FFlagQRCodeCopyUpdates then
		React.useEffect(function()
			local ampFeature
			if FFlagTCPolicyCheckRedirect then
				ampFeature = FStringIsUserInTcEligibleCountryAmpFeature
			else
				ampFeature = FStringCanAccessTrustedContactsAmpFeature
			end

			local upsellFeatureAccess = AmpApiProvider.upsellFeatureAccess(
				ampFeature,
				{},
				FStringCanAccessTrustedContactsAmpNameSpace
			)
			if upsellFeatureAccess.access == AmpEnums.AccessResponseEnum.Granted then
				setState(true)
			end
			setState2(true)
		end, {})
	end

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ref = ref2,
	}, {
		WidePanel = if FFlagQRCodePageVisualRefresh and isWideMode
			then React.createElement(Foundation.View, {
				tag = "bg-over-media-100",
				Size = UDim2.fromScale(0.6, 1),
				ZIndex = 0,
			})
			else nil,

		TopElements = React.createElement(ProfileQRCodeTopElements, {
			appStorageService = props.appStorageService,
			onClose = props.onClose,
			openQrCodeScanner = props.openQrCodeScanner,
			robloxEventReceiver = props.robloxEventReceiver,
		}),

		VerticalScrollView = React.createElement(VerticalScrollView, {
			useAutomaticCanvasSize = true,
			size = if isWideMode then nil else UDim2.new(1, 0, 1, -24),
			canvasSizeY = UDim.new(),
			position = UDim2.new(0, 0, 0, 56),
		}, {
			GradientBackground = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = white,
				BackgroundTransparency = if isWideMode and not FFlagQRCodePageVisualRefresh then 0.7 else 1,

				Position = UDim2.fromScale(0, 0),
				Size = if isWideMode then UDim2.fromScale(0.6, 1) else UDim2.fromScale(1, 1),
				BorderSizePixel = 0,
				[React.Change.AbsoluteSize] = React.useCallback(function(guiObject)
					if guiObject.AbsoluteSize.Y >= 450 then
						setIsSmallScreen(true)
					else
						setIsSmallScreen(false)
					end
				end),
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
				}),

				Content = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Size = if isWideMode then UDim2.new(1, 0, 1, -56) else UDim2.new(1, 0, 0.5, 0),
					BorderSizePixel = 0,
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 24),
						PaddingRight = UDim.new(0, 24),
						PaddingBottom = UDim.new(0, 24),
						PaddingLeft = UDim.new(0, 24),
					}),
					QRCodeView = React.createElement(QRCodeView, {
						layoutOrder = 1,
						isSmallScreen = isSmallScreen,
					}),
					Spacer1 = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						Size = UDim2.fromOffset(0, if isSmallScreen then 12 else 24),
						LayoutOrder = 2,
					}),
					Description = if FFlagQRCodeCopyUpdates and state2 == false
						then React.createElement("Frame", {
							Size = UDim2.new(0, 304, 0, 45),
							BackgroundTransparency = 1,
							LayoutOrder = 3,
						})
						else React.createElement(StyledTextLabel, {
							layoutOrder = 3,
							text = if FFlagQRCodeCopyUpdates and state
								then localization.descriptionTrustedFriends
								else localization.description,
							fontStyle = style.Font.CaptionBody,
							lineHeight = 1,
							colorStyle = style.Theme.TextDefault,
							size = if FFlagQRCodeCopyUpdates and state
								then UDim2.new(0, 304, 0, 0)
								else UDim2.new(1, 0, 0, 0),
							automaticSize = Enum.AutomaticSize.Y,
							textXAlignment = if FFlagQRCodeCopyUpdates and state
								then Enum.TextXAlignment.Left
								else Enum.TextXAlignment.Center,
							textYAlignment = if FFlagQRCodeCopyUpdates and state
								then Enum.TextYAlignment.Top
								else Enum.TextYAlignment.Center,
							fluidSizing = false,
							richText = false,
						}),
					LearnMoreWebLink = if appPolicy
						then (if FFlagQRCodeCopyUpdates and state2 == false then React.createElement("Frame", {
							Size = UDim2.new(0, 304, 0, 15),
							BackgroundTransparency = 1,
							LayoutOrder = 4,
						}) elseif FFlagQRCodeCopyUpdates and state then React.createElement("Frame", {
							Size = UDim2.new(0, 304, 0, 0),
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							LayoutOrder = 4,
						}, {
							Layout = React.createElement("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								VerticalAlignment = Enum.VerticalAlignment.Top,
							}),
							LearnMoreWebLink = React.createElement(InputLabel, {
								tag = "auto-y size-full-0 text-align-x-left",
								RichText = true,
								Text = `<u>{localization.learnMore}</u>`,
								size = InputLabelSize.Small,
								onActivated = onActivated,
							}),
						}) else React.createElement(InputLabel, {
							LayoutOrder = 4,
							tag = "auto-y size-full-0",
							RichText = true,
							Text = `<u>{localization.learnMore}</u>`,
							size = InputLabelSize.Small,
							onActivated = onActivated,
						}))
						else nil,

					ProfileShareButtonContainer = if hasLoaded
						then React.createElement("Frame", {
							AutomaticSize = Enum.AutomaticSize.Y,
							Size = UDim2.fromScale(1, 0),
							BorderSizePixel = 0,
							BackgroundTransparency = 1,
							LayoutOrder = 5,
						}, {
							Layout = React.createElement("UIListLayout", {
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
							}),
							UIPadding = React.createElement("UIPadding", {
								PaddingTop = UDim.new(0, 24),
								PaddingBottom = UDim.new(0, 24),
							}),
							ProfileShareButton = React.createElement(Button, {
								buttonType = ButtonType.PrimarySystem,
								standardSize = StandardButtonSize.Regular,
								text = profileLink,
								icon = icon,
								maxWidth = 304,
								onActivated = profileShareLink.onActivated,
								ref = if FFlagProfileQRCodeFixFocusNavigation then ref else nil,
							}),
						})
						else nil,

					UISizeConstraint = React.createElement("UISizeConstraint", {
						MinSize = Vector2.new(0, 420),
					}),
				}),

				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, style.Theme.BackgroundContrast.Color),
						ColorSequenceKeypoint.new(1, style.Theme.BackgroundContrast.Color),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.4),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			}),
		}),
	})
end

return ProfileQRCodePage