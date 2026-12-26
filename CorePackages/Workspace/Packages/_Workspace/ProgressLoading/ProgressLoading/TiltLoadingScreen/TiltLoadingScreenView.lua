local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Progress = Foundation.Progress
local ProgressShape = Foundation.Enums.ProgressShape

local Badge = Foundation.Badge
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local Enums = Foundation.Enums
local IconSize = Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch
local TiltLockup = require(script.Parent.Components.TiltLockup)
local TiltLoadingScreenStatusPanel = require(script.Parent.Components.TiltLoadingScreenStatusPanel)
local FFlagTiltLoadingScreenConsoleHints = require(parent.SharedFlags).FFlagTiltLoadingScreenConsoleHints
local FFlagTiltLoadingScreenNoRootCanvasGroup = require(parent.SharedFlags).FFlagTiltLoadingScreenNoRootCanvasGroup

local FFlagTiltLoadingScreenCompactLandscapeKeyart = require(ProgressLoading.Flags.FFlagTiltLoadingScreenCompactLandscapeKeyart)
local FFlagTiltLoadingScreenDelayCancelButton = require(ProgressLoading.Flags.FFlagTiltLoadingScreenDelayCancelButton)
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge

local Types = require(script.Parent.Types)

local function TiltLoadingScreenView(props)
	local tokens = useTokens()
	local localization = useLocalization({
		autoTranslate = "CoreScripts.TopBar.LoadingScreen.AutoTranslate",
		back = FFlagTiltLoadingScreenConsoleHints and "CoreScripts.TopBar.Back" or nil,
	})

	local color = if FFlagTiltLoadingScreenNoRootCanvasGroup
		then tokens.Color.Surface.Surface_0.Color3:Lerp(
			tokens.Color.Extended.Black.Black_50.Color3,
			1 - tokens.Color.Extended.Black.Black_50.Transparency
		)
		else nil

	return React.createElement(View, {
		tag = {
			["size-full"] = true,
			["bg-surface-0"] = not FFlagTiltLoadingScreenNoRootCanvasGroup,
		},
		backgroundStyle = if FFlagTiltLoadingScreenNoRootCanvasGroup
			then props.chromeReveal:map(function(value: number)
				return { Color3 = color, Transparency = 1 - value }
			end)
			else nil,

		GroupTransparency = if FFlagTiltLoadingScreenNoRootCanvasGroup
			then nil
			else props.chromeReveal:map(function(value: number)
				return 1 - value
			end),
		testId = "tilt-loading-screen-root",
	}, {
		Overlay = if FFlagTiltLoadingScreenNoRootCanvasGroup
			then nil
			else React.createElement(View, {
				tag = "size-full",
				backgroundStyle = tokens.Color.Extended.Black.Black_50,
				ZIndex = 0,
			}),
		SafeArea = if props.showContent
			then React.createElement(
				View,
				{
					tag = "size-full",
					padding = {
						left = UDim.new(0, props.safeAreaInsets.left),
						top = UDim.new(0, props.safeAreaInsets.top),
						right = UDim.new(0, props.safeAreaInsets.right),
						bottom = UDim.new(0, props.safeAreaInsets.bottom),
					},
					ZIndex = 1,
					Visible = if FFlagTiltLoadingScreenNoRootCanvasGroup
						then props.chromeReveal:map(function(value: number)
							return value >= 1
						end)
						else nil,
					testId = "tilt-loading-screen-safe-area",
				},
				{
					CancelButton = if not isPioneerLaunch() and not props.isDirectionalInput and (not FFlagTiltLoadingScreenDelayCancelButton or props.showCancelButton)
						then React.createElement(
							View,
							{ tag = "col align-x-left align-y-top size-full padding-xlarge", ZIndex = 2 },
							{
								Button = React.createElement(IconButton, {
									icon = Enums.IconName.X,
									variant = Enums.ButtonVariant.Standard,
									size = Enums.InputSize.Large,
									isCircular = true,
									onActivated = props.onCancel,
									testId = "tilt-loading-screen-cancel-button",
								}),
							}
						)
						else nil,

					GamepadCancelHint = if not isPioneerLaunch() and props.isDirectionalInput
						then React.createElement(
							View,
							{
								tag = "col align-x-left align-y-bottom size-full padding-xlarge",
								ZIndex = 2,
								testId = "tilt-loading-screen-gamepad-cancel-hint",
							},
							{
								Hint = React.createElement(
									View,
									{ tag = "row align-y-center gap-small auto-xy padding-x-medium" },
									{
										ButtonIcon = React.createElement(Icon, {
											LayoutOrder = 1,
											name = props.gamepadCancelIcon,
											size = IconSize.Medium,
											style = tokens.Color.System.Contrast,
										}),
										Label = React.createElement(Text, {
											LayoutOrder = 2,
											Text = localization.back,
											tag = "auto-xy text-title-large content-system-contrast",
										}),
									}
								),
							}
						)
						else nil,

					Layout = React.createElement(
						View,
						{ tag = "col size-full", ZIndex = 1 },
						{
							Content = React.createElement(
								View,
								{
									LayoutOrder = 1,
									tag = "col align-x-center align-y-center grow gap-large size-full-0 padding-x-xxlarge",
									testId = "tilt-loading-screen-lockup-slot",
								},
								{
									Lockup = React.createElement(TiltLockup, {
										LayoutOrder = 1,
										gameName = if props.gameData then props.gameData.name else nil,
										creatorName = if props.gameData then props.gameData.creator else nil,
										isCreatorVerified = if props.gameData then props.gameData.verified else nil,
										thumbnailUrl = props.thumbnailUrl,
										onThumbnailLoaded = props.onThumbnailLoaded,
										animation = props.animation,
										compactKeyart = if FFlagTiltLoadingScreenCompactLandscapeKeyart
											then props.isCompactKeyart
											else nil,
									}),

									AutoTranslate = if props.isAutoTranslated
										then React.createElement(View, {
											LayoutOrder = 2,
											tag = "auto-xy",
											GroupTransparency = props.animation.creator.reveal:map(function(value)
												return 1 - value
											end),
										}, {
											Badge = React.createElement(Badge, {
												text = localization.autoTranslate,
												variant = Enums.BadgeVariant.Neutral,
												shape = Enums.BadgeShape.Box,
												icon = {
													name = Enums.IconName.LanguageCharacters,
													size = Enums.IconSize.XSmall,
													position = Enums.IconPosition.Left,
												},
											}),
										})
										else nil,
								}
							),

							StatusPanel = React.createElement(TiltLoadingScreenStatusPanel, {
								LayoutOrder = 3,
								status = props.statusPanel.status,
								statusText = props.statusPanel.statusText,
								queuePosition = props.statusPanel.queuePosition,
								queueTreatment = props.statusPanel.queueTreatment,
								followUserId = props.statusPanel.followUserId,
								isSubjectToChinaPolicies = props.statusPanel.isSubjectToChinaPolicies,
								onAutoJoinNewServer = props.statusPanel.onAutoJoinNewServer,
								onJoinNewServer = props.statusPanel.onJoinNewServer,
								onJoinTheLine = props.statusPanel.onJoinTheLine,
								onShowConnectionHealth = props.statusPanel.onShowConnectionHealth,
								ratingDisplay = if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil,
							}),
							ProgressBar = if props.statusPanel.queueTreatment == nil
								then React.createElement(View, {
									LayoutOrder = 4,
									testId = "tilt-loading-screen-progress-slot",
									tag = {
										["size-full-0 auto-y padding-x-medium padding-bottom-xlarge"] = props.isMobile,
										["size-full-0 auto-y"] = not props.isMobile,
									},
								}, {
									Bar = React.createElement(Progress, {
										shape = ProgressShape.Bar,
										testId = "loading-screen-progress-bar",
									}),
								})
								else nil,
						}
					),
				}
			)
			else nil,
	})
end

return React.memo(TiltLoadingScreenView)