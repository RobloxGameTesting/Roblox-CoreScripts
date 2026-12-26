local Players = game:GetService("Players")

local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local Responsive = require(parent.Responsive)
local UserLib = require(parent.UserLib)

local View = Foundation.View
local Icon = Foundation.Icon
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local FoundationProvider = Foundation.FoundationProvider
local IconName = Foundation.Enums.IconName
local ColorMode = Foundation.Enums.ColorMode
local useTokens = Foundation.Hooks.useTokens
local usePreferences = Foundation.Hooks.usePreferences
local useDeviceType = RobloxAppHooks.useDeviceType
local useDeviceInsets = Responsive.useDeviceInsets
local usePreferredInput = Responsive.usePreferredInput
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSignalState = require(parent.SignalsReact).useSignalState
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local getStandardSizeAvatarHeadShotRbxthumb = UserLib.Utils.getStandardSizeAvatarHeadShotRbxthumb
local useAssetFetchStatus = require(parent.RoactUtils).Hooks.useAssetFetchStatus
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local FFlagSplitPaneMicroGamepadPointerControls = require(parent.SharedFlags).FFlagSplitPaneMicroGamepadPointerControls
local VerifiedBadge = require(parent.VerifiedBadges.VerifiedBadge)

local function noOp() end

local function TourProfileChip(props)
	local tokens = useTokens()
	local isSuccess = useAssetFetchStatus(props.thumbnail) == Enum.AssetFetchStatus.Success
	return React.createElement(View, {
		tag = "row align-y-center gap-medium size-0-1000 auto-x padding-xsmall radius-medium",
		LayoutOrder = props.layoutOrder,
		testId = "split-pane-educational-tour--profile-chip",
	}, {
		AvatarThumbnail = React.createElement(View, {
			tag = "size-1000-1000 radius-circle",
			backgroundStyle = tokens.Color.Common.Shimmer,
			LayoutOrder = 1,
		}, {
			ThumbnailShimmer = if not props.isUserLoaded or not isSuccess
				then React.createElement(Skeleton, { radius = Foundation.Enums.Radius.Circle, ZIndex = 1 })
				else nil,

			Thumbnail = React.createElement(Image, {
				tag = "size-full radius-circle",
				Image = props.thumbnail,
				ZIndex = 2,
			}),
		}),
		TextStack = React.createElement(View, { tag = "auto-xy", LayoutOrder = 2 }, {
			DisplayNameRow = React.createElement(
				View,
				{ tag = "row align-y-center gap-small auto-xy", LayoutOrder = 1 },
				{
					DisplayNameShimmer = if not props.isUserLoaded
						then React.createElement(Skeleton, {
							radius = Foundation.Enums.Radius.Small,
							Size = UDim2.fromOffset(tokens.Size.Size_3000, tokens.Size.Size_300),
						})
						else nil,

					DisplayNameText = if props.isUserLoaded
						then React.createElement(Text, {
							tag = "auto-xy content-inverse-emphasis",
							fontStyle = tokens.Typography.TitleLarge,
							Text = props.name,
							LayoutOrder = 1,
						})
						else nil,

					VerifiedBadge = if props.isUserLoaded and props.isVerified
						then React.createElement(VerifiedBadge, {
							size = Foundation.Enums.IconSize.Large,
							LayoutOrder = 2,
						})
						else nil,

					SubscriberBadge = if props.isUserLoaded and props.showSubscriberBadge
						then React.createElement(Icon, {
							name = IconName.RobloxPlus,
							size = Foundation.Enums.IconSize.Small,
							style = tokens.Inverse.Content.Emphasis,
							LayoutOrder = 3,
						})
						else nil,
				}
			),
		}),
	})
end

local forwardRef = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local v = if props.usesOverMediaStyle then tokens.Color.ActionOverMedia else tokens.Color.ActionUtility
	return React.createElement(View, {
		ref = ref,
		tag = "row align-x-center align-y-center",
		Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
		cornerRadius = UDim.new(0, if props.isCircular then tokens.Radius.Circle else tokens.Radius.Medium),
		backgroundStyle = v.Background,
		stroke = if v.Border ~= nil then { Color = v.Border.Color3, Transparency = v.Border.Transparency } else nil,

		testId = props.testId,
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = React.createElement(Icon, {
			name = props.icon,
			size = tokens.Size.Size_600,
			style = v.Foreground,
			LayoutOrder = 1,
		}),
	})
end)

local forwardRef2 = React.forwardRef(function(props, ref)
	local tokens = useTokens()
	local actionOverMedia = tokens.Color.ActionOverMedia
	return React.createElement(View, {
		ref = ref,
		tag = "row align-x-center align-y-center gap-small padding-medium clip",

		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, tokens.Size.Size_1000),
		cornerRadius = UDim.new(0, tokens.Radius.Medium),
		backgroundStyle = actionOverMedia.Background,
		stroke = if actionOverMedia.Border ~= nil
			then { Color = actionOverMedia.Border.Color3, Transparency = actionOverMedia.Border.Transparency }
			else nil,

		testId = props.testId,
		LayoutOrder = props.LayoutOrder,
	}, {
		Label = React.createElement(Text, {
			tag = "shrink size-0-full auto-x text-label-medium text-truncate-end",

			Text = props.text,
			textStyle = actionOverMedia.Foreground,
			LayoutOrder = 1,
		}),
	})
end)

local function getHasRobloxSubscription(localPlayer) -- 1 equivalent call inferred from this helper
	if localPlayer == nil then
		return false
	end

	local success, result = pcall(function()
		return localPlayer.HasRobloxSubscription == true
	end)
	return success and result
end

local function TourOwnedSupportPaneChrome(props)
	local tokens = useTokens()
	local device = useDeviceType()
	local preferences = usePreferences()
	local deviceInsets = useDeviceInsets()
	local preferredInput = usePreferredInput()
	local isDirectional = preferredInput == Responsive.Input.Directional
	local isTvRemoteDevice = if FFlagSplitPaneMicroGamepadPointerControls then useIsTvRemoteDevice() else false

	local v = isDirectional and not isTvRemoteDevice
	local localization = useLocalization({ editAvatarButtonText = "Feature.SplitPane.EditAvatarButtonText" })
	local signalState = useSignalState(LocalUserIdStore.getCurrentUserId)
	local localPlayer = Players.LocalPlayer
	local isUserLoaded = localPlayer ~= nil and signalState ~= ""
	local hasRobloxSubscription = getHasRobloxSubscription(localPlayer) -- inferred equivalent call
	local appPolicy = useAppPolicy(function(p)
		return p.getShowDisplayName()
	end)

	local function scopedStyle(colorMode) -- 4 equivalent calls inferred from this helper
		return {
			colorMode = colorMode,
			device = device,
			preferences = preferences,
		}
	end

	return React.createElement("Frame", {
		Name = "TourOwnedSupportPaneChrome",
		Position = UDim2.fromOffset(props.supportPaneRect.Min.X, props.supportPaneRect.Min.Y),
		Size = UDim2.fromOffset(
			props.supportPaneRect.Max.X - props.supportPaneRect.Min.X,
			props.supportPaneRect.Max.Y - props.supportPaneRect.Min.Y
		),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, {
		InputSink = React.createElement("TextButton", {
			Name = "InputSink",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Active = true,
			Selectable = false,
			Text = "",
			ZIndex = 2,
			[React.Event.Activated] = noOp,
		}),

		Vignette = React.createElement("Frame", {
			Name = "Vignette",
			Position = UDim2.fromOffset(0, -deviceInsets.top),
			Size = UDim2.new(1, deviceInsets.right, 1, deviceInsets.top + deviceInsets.bottom),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, {
			TopScrim = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 158),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			BottomScrim = React.createElement("Frame", {
				Position = UDim2.new(0, 0, 1, 0),
				AnchorPoint = Vector2.new(0, 1),
				Size = UDim2.new(1, 0, 0, 158),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.3,
				BorderSizePixel = 0,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			}),
		}),
		Content = React.createElement(
			View,
			{ tag = "size-full-full margin-x-medium padding-y-small", ZIndex = 4 },
			{
				BottomPaneTooltipAnchor = React.createElement("Frame", {
					ref = props.onBottomPaneTooltipAnchorInstanceChanged,
					Position = UDim2.new(0, 0, 1, tokens.Padding.Small),
					AnchorPoint = Vector2.new(0, 1),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}),
				GamepadStepTwoTooltipAnchor = if v
					then React.createElement("Frame", {
						Name = "GamepadStepTwoTooltipAnchor",
						ref = props.onGamepadStepTwoTooltipAnchorInstanceChanged,
						Position = UDim2.new(0.5, 0, 1, -16),
						AnchorPoint = Vector2.new(0.5, 0),
						Size = UDim2.fromOffset(1, 1),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					})
					else nil,

				GamepadFinalTooltipAnchor = if isDirectional
					then React.createElement("Frame", {
						Name = "GamepadFinalTooltipAnchor",
						ref = props.onGamepadFinalTooltipAnchorInstanceChanged,
						Position = UDim2.new(0.5, 0, 150 / 217, 0),
						AnchorPoint = Vector2.new(0.5, 0),
						Size = UDim2.fromOffset(1, 1),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					})
					else nil,

				OverMediaScope = React.createElement(View, { Size = UDim2.fromScale(1, 1) }, {
					OverMediaProvider = React.createElement(FoundationProvider, scopedStyle(ColorMode.Light), { -- inferred equivalent call
						TopArea = React.createElement(
							View,
							{
								tag = "row align-y-center anchor-top-center size-full-1200",
								Position = UDim2.new(0.5, 0, 0, props.topInset),
								padding = if not v
									then {
										right = UDim.new(0, -tokens.Padding.Small),
									}
									else nil,
							},
							{
								ProfileChip = React.createElement(TourProfileChip, {
									isUserLoaded = isUserLoaded,
									thumbnail =
										if isUserLoaded then getStandardSizeAvatarHeadShotRbxthumb(signalState) else nil,

									name = if localPlayer
										then (if appPolicy then localPlayer.DisplayName else localPlayer.Name)
										else nil,

									isVerified = if localPlayer then localPlayer.HasVerifiedBadge else nil,
									showSubscriberBadge = hasRobloxSubscription,
									layoutOrder = 1,
								}),
								Spacer = React.createElement(View, {
									tag = "grow auto-y",
									LayoutOrder = 2,
								}),
								CollapseButton = if not v
									then React.createElement(View, {
										AutomaticSize = Enum.AutomaticSize.XY,
										LayoutOrder = 3,
									}, {
										DarkScope = React.createElement(
											FoundationProvider,
											scopedStyle(ColorMode.Dark), -- inferred equivalent call
											{
												CollapseButton = React.createElement(forwardRef, {
													ref = props.onTopRightControlInstanceChanged,
													testId = "split-pane-educational-tour--collapse",
													icon = IconName.RectangleRightPaneChevronRight,
													LayoutOrder = 3,
												}),
											}
										),
									})
									else nil,

								TopEditAvatarButton = if v
									then React.createElement(forwardRef2, {
										ref = props.onTopRightControlInstanceChanged,
										testId = "split-pane-educational-tour--top-edit-avatar",
										text = localization.editAvatarButtonText,
										LayoutOrder = 3,
									})
									else nil,
							}
						),
					}),
				}),

				MiddleAreaScope = if not v
					then React.createElement(View, { Size = UDim2.fromScale(1, 1) }, {
						LightScope = React.createElement(FoundationProvider, scopedStyle(ColorMode.Light), { -- inferred equivalent call
							MiddleArea = React.createElement(
								View,
								{ tag = "row position-center-center anchor-center-center size-full-1000" },
								{
									Spacer = React.createElement(View, {
										tag = "grow auto-y",
										LayoutOrder = 1,
									}),
									RightChevron = React.createElement(forwardRef, {
										testId = "split-pane-educational-tour--next-avatar",
										icon = IconName.ChevronLargeRight,
										isCircular = true,
										usesOverMediaStyle = true,
										LayoutOrder = 3,
									}),
								}
							),
						}),
					})
					else nil,

				BottomAreaScope = if not v
					then React.createElement(View, { Size = UDim2.fromScale(1, 1) }, {
						LightScope = React.createElement(FoundationProvider, scopedStyle(ColorMode.Light), { -- inferred equivalent call
							BottomArea = React.createElement(
								View,
								{
									tag = "row align-x-center position-bottom-center anchor-bottom-center size-full-1200 padding-bottom-small",
								},
								{
									EditAvatarButton = React.createElement(forwardRef2, {
										testId = "split-pane-educational-tour--edit-avatar",
										text = localization.editAvatarButtonText,
									}),
								}
							),
						}),
					})
					else nil,
			}
		),
	})
end

return TourOwnedSupportPaneChrome