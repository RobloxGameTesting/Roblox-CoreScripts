local CorePackages = game:GetService("CorePackages")

local UIBlox = require(CorePackages.Packages.UIBlox)
local React = require(CorePackages.Packages.React)
local Cryo = require(CorePackages.Packages.Cryo)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local useStyle = UIBlox.Core.Style.useStyle

local ButtonStack = UIBlox.App.Button.ButtonStack
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Package = script.Parent.Parent
local Assets = require(Package.Resources.Assets)
local Divider = require(Package.Components.Divider)
local ScreenshotHighlighter = require(Package.Components.ScreenshotHighlighter)
local VirtualKeyboardMonitor = require(Package.Utility.VirtualKeyboardMonitor)
local ScreenshotDialogPortraitModeHeader = require(Package.Components.ScreenshotDialogPortraitModeHeader)
local ScreenshotDialogLandscapeModeHeader = require(Package.Components.ScreenshotDialogLandscapeModeHeader)
local ReportAnythingAnalytics = require(Package.Utility.ReportAnythingAnalytics)

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local function PortraitModeFooter(props)
	return React.createElement("Frame", {
		BackgroundTransparency = 0,
		Size = UDim2.new(1, 0, 0, 60),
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
			Size = UDim2.new(0, 400, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 12),
				PaddingLeft = UDim.new(0, 32),
				PaddingRight = UDim.new(0, 32),
			}),
			ActionButtons = React.createElement(ButtonStack, {
				marginBetween = 8,
				buttons = {
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = function()
								props.finishAnnotationAction(props.annotationPoints)
							end,
							text = RobloxTranslator:FormatByKey("Feature.ReportAbuse.Action.Next"),
						},
					},
				},
			}),
		}),
	})
end

local function ScreenshotDialog(props)
	local style = useStyle()
	local theme = style.Theme

	local instance = VirtualKeyboardMonitor.getInstance()
	local function fn()
		warn("OverlayActivated")
		if instance:isKeyboardJustOff() then
			return
		end
		if props.dismissAction then
			warn("Menu dismissed")
			props.dismissAction()
		end
	end

	local annotationPoints, setAnnotationPoints = React.useState(Cryo.Dictionary.join(
		{},
		props.initialAnnotationPoints or {}
	))
	local state, setState = React.useState({})

	local callback = React.useCallback(function()
		setAnnotationPoints(table.clone(annotationPoints))
	end, { setAnnotationPoints, annotationPoints })

	local backAction = React.useCallback(function()
		props.reportAnythingAnalytics.incrementAnnotationBack()
		props.backAction()
	end, { props.backAction, props.reportAnythingAnalytics })

	local handleAnnotationPoints = React.useCallback(function(_)
		props.reportAnythingAnalytics.incrementAnnotationPlace()
		callback()

		setState({})
	end, { setState, callback, props.reportAnythingAnalytics })

	local undoAnnotationPoints = React.useCallback(function()
		if #annotationPoints > 0 then
			props.reportAnythingAnalytics.incrementAnnotationUndo()

			table.insert(state, 1, annotationPoints[#annotationPoints])
			table.remove(annotationPoints, #annotationPoints)
			callback()
		end
	end, { callback, annotationPoints, state, props.reportAnythingAnalytics })

	local redoAnnotationPoints = React.useCallback(function()
		if #state > 0 then
			props.reportAnythingAnalytics.incrementAnnotationRedo()

			table.insert(annotationPoints, state[1])
			table.remove(state, 1)
			callback()
		end
	end, { callback, annotationPoints, state, props.reportAnythingAnalytics })

	local finishAnnotationAction = React.useCallback(function(p)
		props.reportAnythingAnalytics.setAnnotationNext()
		props.finishAnnotationAction(p)
	end, { props.finishAnnotationAction, props.reportAnythingAnalytics })

	local isUndoEnabled = #annotationPoints > 0
	local isRedoEnabled = #state > 0

	return React.createElement("TextButton", {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		BackgroundColor3 = theme.Overlay.Color,
		BackgroundTransparency = theme.Overlay.Transparency,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 10,
		Text = "",
		[React.Event.Activated] = fn,
	}, {
		ScreenshotDialog = React.createElement(ImageSetButton, {
			Active = true,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = Assets.Images.RoundedRect.Image,
			ImageColor3 = theme.BackgroundUIDefault.Color,
			ImageTransparency = theme.BackgroundUIDefault.Transparency,
			ScaleType = Assets.Images.RoundedRect.ScaleType,
			SliceCenter = Assets.Images.RoundedRect.SliceCenter,
		}, {
			HeaderAndContent = React.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, if props.isSmallPortraitMode then -60 else 0),
				BackgroundTransparency = 1,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Header = if props.isSmallPortraitMode
					then React.createElement(ScreenshotDialogPortraitModeHeader, {
						titleText = props.titleText,
						backAction = backAction,
						undoAnnotationPoints = undoAnnotationPoints,
						redoAnnotationPoints = redoAnnotationPoints,
						isRedoEnabled = isRedoEnabled,
						isUndoEnabled = isUndoEnabled,
						annotationPoints = annotationPoints,
					})
					else React.createElement(ScreenshotDialogLandscapeModeHeader, {
						titleText = props.titleText,
						backAction = backAction,
						finishAnnotationAction = finishAnnotationAction,
						undoAnnotationPoints = undoAnnotationPoints,
						redoAnnotationPoints = redoAnnotationPoints,
						isRedoEnabled = isRedoEnabled,
						isUndoEnabled = isUndoEnabled,
						annotationPoints = annotationPoints,
					}),
				Divider = React.createElement(Divider, { LayoutOrder = 2 }),
				ScreenshotAnnotation = React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 3,
					Size = UDim2.new(1, 0, 1, -49),
					ZIndex = 1,
				}, {
					Container = React.createElement("Frame", {
						Size = UDim2.fromScale(1, 1),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						BackgroundTransparency = 1,
					}, {
						Layout = React.createElement("UIListLayout", {
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						Padding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, 16),
							PaddingBottom = UDim.new(0, 16),
							PaddingLeft = UDim.new(0, 16),
							PaddingRight = UDim.new(0, 16),
						}),
						AnnotationLayer = React.createElement("Frame", {
							Size = UDim2.new(1, 0, 1, 0),
							BorderSizePixel = 2,
							BorderMode = Enum.BorderMode.Outline,
							BorderColor3 = Color3.fromRGB(255, 255, 255),
						}, {
							UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
								AspectRatio = props.imageAspectRatio,
							}),
							ScreenshotImage = React.createElement("ImageLabel", {
								Size = UDim2.fromScale(1, 1),
								Image = props.screenshot,
								ScaleType = Enum.ScaleType.Fit,
								ZIndex = 1,
							}, {}),
							Highlighter = React.createElement(ScreenshotHighlighter, {
								annotationPoints = annotationPoints,
								handleAnnotationPoints = handleAnnotationPoints,
								setAnnotationCircleRadius = props.setAnnotationCircleRadius,
								setAnnotationAreaDimensions = props.setAnnotationAreaDimensions,
								ZIndex = 3,
							}, {}),
						}),
					}),
				}),
			}),
			Footer = if props.isSmallPortraitMode
				then React.createElement(PortraitModeFooter, {
					finishAnnotationAction = finishAnnotationAction,
					annotationPoints = annotationPoints,
				})
				else nil,
		}),
	})
end

return ScreenshotDialog