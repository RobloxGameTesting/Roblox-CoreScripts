local CorePackages = game:GetService("CorePackages")

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local React = require(CorePackages.Packages.React)

local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local HeaderBar = UIBlox.App.Bar.HeaderBar
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.ImageSet.Enum.IconSize
local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle
local Button = UIBlox.App.Button.Button
local StandardButtonSize = UIBlox.App.Button.Enum.StandardButtonSize

local Package = script.Parent.Parent
local Assets = require(Package.Resources.Assets)
local Divider = require(Package.Components.Divider)
local RestartScreenshotDialog = require(Package.Components.RestartScreenshotDialog)
local ReportAnythingAnalytics = require(Package.Utility.ReportAnythingAnalytics)

local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local usePreferredInput = Responsive.usePreferredInput

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local function ScreenshotReviewDialogSmallPortraitModeHeaderRight(props)
	local state, setState = React.useState(0)
	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, { setState })
	local onActivated = React.useCallback(function()
		props.setShowRestartDialog(true)
	end, { props.setShowRestartDialog })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Text = React.createElement("TextLabel", {
			LayoutOrder = -1,
			Text = RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.SceneCaptured"),
			Font = props.font.Header2.Font,
			TextColor3 = props.theme.TextEmphasis.Color,
			TextTransparency = props.theme.TextEmphasis.Transparency,
			TextSize = 20,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,

			Size = UDim2.new(0, props.viewportUISafeAreaWidth - state - 50, 1, 0),
			BackgroundTransparency = 1,
		}),
		RetakeButton = React.createElement(Button, {
			buttonType = ButtonType.Secondary,
			text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Action.Retake"),
			fitContent = true,
			standardSize = StandardButtonSize.XSmall,
			onActivated = onActivated,
			[React.Change.AbsoluteSize] = callback,
		}),
	})
end

local function ScreenshotReviewDialog(props)
	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	if not RobloxTranslator then
		return nil
	end

	local yOffset = 60
	if props.isSmallPortraitMode then
		yOffset = 104
	end

	local onActivated = React.useCallback(function()
		props.reportAnythingAnalytics.incrementPreviewBack()
		props.onBack()
	end, { props.onBack, props.reportAnythingAnalytics })

	local onActivated2 = React.useCallback(function()
		props.reportAnythingAnalytics.incrementPreviewAttach()
		props.onSkip()
	end, { props.onSkip, props.reportAnythingAnalytics })

	local state, setState = React.useState(false)

	local onActivated3 = React.useCallback(function()
		props.reportAnythingAnalytics.incrementRetake()
		setState(true)
	end, { setState, props.reportAnythingAnalytics })

	local onRestart = React.useCallback(function()
		props.reportAnythingAnalytics.setRetakeAbandon()
		props.onRestart()
	end, { props.onRestart, props.reportAnythingAnalytics })

	local onActivated4 = React.useCallback(function()
		props.reportAnythingAnalytics.incrementHighlightScene()
		props.onNextPage()
	end, { props.onNextPage, props.reportAnythingAnalytics })

	local style = useStyle()
	local theme = style.Theme
	local font = style.Font

	local udim
	if props.viewportUISafeAreaHeight >= 800 then
		udim = UDim2.new(0, 800, 0, 800)
	else
		udim = UDim2.new(1, 0, 1, 0)
	end
	return React.createElement("TextButton", {
		Selectable = false,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundColor3 = theme.Overlay.Color,
		BackgroundTransparency = theme.Overlay.Transparency,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10,
		Text = "",
		[React.Event.Activated] = onActivated,
	}, {
		Container = React.createElement("Frame", {
			Size = if props.isSmallPortraitMode then UDim2.new(1, 0, 1, 0) else udim,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BorderSizePixel = 0,
			BackgroundColor3 = theme.Overlay.Color,
			BackgroundTransparency = 0,
			ZIndex = 10,
		}, {
			RestartDialog = state and React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				FocusNavigationCoreScriptsWrapper = React.createElement(FocusRoot, {
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
					isIsolated = true,
					isAutoFocusRoot = true,
				}, {
					DialogBody = React.createElement(RestartScreenshotDialog, {
						ZIndex = 3,
						isSmallPortraitMode = props.isSmallPortraitMode,
						onCancel = function()
							setState(false)
						end,
						onRestart = onRestart,
					}),
				}),
			}),
			RestartDialogMask = state and React.createElement(ImageSetButton, {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 0.2,
				BackgroundColor3 = theme.BackgroundUIDefault.Color,
				Active = true,
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Image = Assets.Images.RoundedRect.Image,
				ImageColor3 = theme.BackgroundUIDefault.Color,
				ImageTransparency = 1,
				ScaleType = Assets.Images.RoundedRect.ScaleType,
				SliceCenter = Assets.Images.RoundedRect.SliceCenter,
			}, {}),
			ScreenshotDialog = React.createElement(ImageSetButton, {
				Active = true,
				Selectable = false,
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = Assets.Images.RoundedRect.Image,
				ImageColor3 = theme.BackgroundUIDefault.Color,
				ImageTransparency = theme.BackgroundUIDefault.Transparency,
				ScaleType = Assets.Images.RoundedRect.ScaleType,
				SliceCenter = Assets.Images.RoundedRect.SliceCenter,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				HeaderAndContent = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, -yOffset),
					BackgroundTransparency = 1,
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Header = React.createElement("Frame", {
						BackgroundTransparency = 0,
						BackgroundColor3 = Color3.fromHex("#4F545F"),
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 48),
					}, {
						Bar = React.createElement(HeaderBar, {
							backgroundTransparency = 1,
							barHeight = 48,
							margin = 12,
							renderLeft = function()
								return React.createElement(IconButton, {
									iconSize = IconSize.Medium,
									icon = Images["icons/navigation/pushBack"],
									onActivated = onActivated,
								})
							end,

							renderRight = function()
								if props.isSmallPortraitMode then
									return React.createElement(ScreenshotReviewDialogSmallPortraitModeHeaderRight, {
										onActivated = onActivated3,
										font = font,
										theme = theme,
										viewportUISafeAreaWidth = props.viewportUISafeAreaWidth,
									})
								end
								return React.createElement(Button, {
									buttonType = ButtonType.Secondary,
									text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Action.Retake"),
									fitContent = true,
									standardSize = StandardButtonSize.XSmall,
									onActivated = onActivated3,
								})
							end,
							title = if props.isSmallPortraitMode
								then nil
								else RobloxTranslator:FormatByKey("Feature.SettingsHub.Label.SceneCaptured"),
							isSecondary = props.isSmallPortraitMode,
						}),
					}),
					Divider = React.createElement(Divider, { LayoutOrder = 2 }),
					ScreenshotBody = React.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 3,
						Size = UDim2.new(1, 0, 1, -60),
						ZIndex = 10,
					}, {
						Padding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, 16) }),
						Layout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						ScreenshotContainer = React.createElement("Frame", {
							Size = UDim2.new(1, 0, 1, -32),
							BackgroundTransparency = 2,
							LayoutOrder = 1,
						}, {
							Padding = React.createElement("UIPadding", {
								PaddingTop = UDim.new(0, 12),
								PaddingBottom = UDim.new(0, 12),
								PaddingLeft = UDim.new(0, 16),
								PaddingRight = UDim.new(0, 16),
							}),
							Screenshot = React.createElement("Frame", {
								Size = UDim2.new(1, 0, 1, 0),
								Position = UDim2.fromScale(0.5, 0.5),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BorderSizePixel = 2,
								BorderMode = Enum.BorderMode.Outline,
								BorderColor3 = Color3.fromRGB(255, 255, 255),
								LayoutOrder = 1,
							}, {
								UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
									AspectRatio = props.imageAspectRatio,
								}),
								ScreenshotImage = React.createElement(ImageSetButton, {
									Active = true,
									Selectable = not isDirectional,
									Size = UDim2.fromScale(1, 1),
									Image = props.screenshot,
									ZIndex = 1,
									AnchorPoint = Vector2.new(0.5, 0.5),
									Position = UDim2.fromScale(0.5, 0.5),
									BackgroundTransparency = 1,
									ScaleType = Enum.ScaleType.Fit,
									SliceCenter = Assets.Images.RoundedRect.SliceCenter,
									[React.Event.Activated] = onActivated4,
								}),
							}),
						}),
						Description = React.createElement("TextLabel", {
							Text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Message.ProblemNotInScene"),
							FontFace = normalizeFontFace(style.Tokens.Typography.HeadingSmall.Font),
							LayoutOrder = 2,
							TextColor3 = theme.TextEmphasis.Color,
							TextTransparency = theme.TextEmphasis.Transparency,
							TextSize = if props.isSmallPortraitMode then 12 else 20,
							TextXAlignment = Enum.TextXAlignment.Center,
							TextWrapped = true,
							Size = UDim2.new(1, -24, 0, if props.isSmallPortraitMode then 24 else 40),
							BackgroundTransparency = 1,
						}),
					}),
				}),
				Footer = React.createElement("Frame", {
					BackgroundTransparency = 0,
					Size = UDim2.new(1, 0, 0, yOffset),
					BackgroundColor3 = Color3.fromHex("#4F545F"),
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					LayoutOrder = 4,
				}, {
					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
					}),
					Container = React.createElement("Frame", {
						Size = if props.isSmallPortraitMode
							then UDim2.new(1, 0, 1, 0)
							else UDim2.new(0, if props.isSmallPortraitMode then 400 else 612, 1, 0),
						BackgroundTransparency = 1,
					}, {
						Padding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, 12),
							PaddingBottom = UDim.new(0, 12),
							PaddingLeft = UDim.new(0, 16),
							PaddingRight = UDim.new(0, 16),
						}),
						ActionButtons = React.createElement(ButtonStack, {
							forcedFillDirection = if props.isSmallPortraitMode then Enum.FillDirection.Vertical else nil,
							marginBetween = 8,

							buttons = {
								{
									buttonType = ButtonType.Secondary,
									props = {
										onActivated = onActivated2,
										text = RobloxTranslator:FormatByKey(
											"Feature.ReportAbuse.Action.AttachScreenshot"
										),
									},
								},
								if isDirectional then nil else {
									buttonType = ButtonType.PrimarySystem,
									props = {
										onActivated = onActivated4,
										text = RobloxTranslator:FormatByKey(
											"Feature.ReportAbuse.Action.HighlightScene"
										),
									},
								},
							},
						}),
					}),
				}),
			}),
		}),
	})
end

return ScreenshotReviewDialog