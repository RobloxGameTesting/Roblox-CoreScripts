local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local SystemInfoProtocol = require(parent.SystemInfoProtocol)
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local Checkbox = Foundation.Checkbox
local BugReporterTypes = require(script.Parent.BugReporterTypes)

local FFlagInAppBugReporterReportMenuEntry = require(parent.SharedFlags).FFlagInAppBugReporterReportMenuEntry
local FFlagBugReporterInExpShowBeforeScreenshot = require(script.Parent.Flags.FFlagBugReporterInExpShowBeforeScreenshot)

local function BugReporterModal(props)
	local localizedStrings = props.localizedStrings
	local localizedDeviceSummary = props.localizedDeviceSummary
	local screenSize = props.screenSize
	local bottomInset = props.bottomInset
	local designTokens = props.designTokens
	local size_s = {
		modalTitleHeight = designTokens.Size.Size_1200,
		modalPadding = designTokens.Size.Size_1200,
		modalButtonHeight = designTokens.Size.Size_900,
		contentPadding = designTokens.Size.Size_600,
		labelPadding = designTokens.Size.Size_300,
		screenShotHeight = designTokens.Size.Size_2200,
	}
	local screenshotContentId = props.screenshotContentId
	local scrollContentHeight = props.scrollContentHeight
	local onListLayoutSizeChange = props.onListLayoutSizeChange
	local commentText = props.commentText
	local commentErrorMessage = props.commentErrorMessage
	local onCommentTextChange = props.onCommentTextChange
	local canSubmit = props.canSubmit
	local onSubmit = props.onSubmit
	local onClose = props.onClose
	local onScreenKeyboardSize = props.onScreenKeyboardSize
	local y = onScreenKeyboardSize.Y
	local flag = y > 0
	local yOffset = -y + bottomInset
	local modalPadding = if flag then 0 else size_s.modalPadding
	local y2 = screenSize.Y
		- y
		- size_s.modalTitleHeight
		- size_s.modalPadding * 2
		- size_s.modalButtonHeight
		- modalPadding

	local y3 = size_s.screenShotHeight + size_s.contentPadding * 2 + size_s.labelPadding

	local ref = React.useRef(nil)
	React.useEffect(function()
		local current = ref.current

		if current and flag then
			current.CanvasPosition = Vector2.new(0, y3)
		end
	end, { flag, y3 })

	React.useEffect(function()
		props.onLoad()
	end, {})

	return React.createElement(PartialPageModal, {
		title = localizedStrings.title,
		screenSize = screenSize,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = onSubmit,
						isDisabled = canSubmit == false,
						text = localizedStrings.submit,
					},
				},
			},
		},
		onCloseClicked = onClose,
		position = flag and UDim2.new(0.5, 0, 1, yOffset) or nil,
		anchorPoint = flag and Vector2.new(0.5, 1) or nil,
		marginSize = 0,
	}, {
		Content = React.createElement(VerticalScrollView, {
			size = UDim2.new(
				1,
				0,
				0,
				math.min(scrollContentHeight + 2 * size_s.contentPadding, y2)
			),
			useAutomaticCanvasSize = true,
			canvasSizeY = UDim.new(),
			elasticBehavior = Enum.ElasticBehavior.Never,
			scrollingFrameRef = ref,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, size_s.contentPadding),
				[React.Change.AbsoluteContentSize] = onListLayoutSizeChange,
			}),
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, size_s.contentPadding),
				PaddingBottom = UDim.new(0, size_s.contentPadding),
				PaddingLeft = UDim.new(0, size_s.contentPadding),
				PaddingRight = UDim.new(0, size_s.contentPadding),
			}),
			ScreenshotContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					Padding = UDim.new(0, size_s.labelPadding),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Bottom,
					ItemLineAlignment = Enum.ItemLineAlignment.End,
				}),
				Screenshot = React.createElement("ImageLabel", {
					BackgroundTransparency = 0,

					BackgroundColor3 = if FFlagBugReporterInExpShowBeforeScreenshot
						then designTokens.Color.Surface.Surface_200.Color3
						else nil,

					Size = UDim2.new(1, 0, 0, size_s.screenShotHeight),
					Image = screenshotContentId,
					ScaleType = Enum.ScaleType.Tile,
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					LayoutOrder = 1,
				}, {
					UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
						AspectRatio = math.max(1, screenSize.X) / math.max(1, screenSize.Y),
					}),
				}),
				ScreenshotIncluded = if FFlagInAppBugReporterReportMenuEntry
					then React.createElement(Checkbox, {
						label = "",
						isChecked = props.isScreenshotIncluded,
						onActivated = props.onScreenshotIncludedChange,
						LayoutOrder = 2,
						testId = "BugReporterScreenshotIncluded",
					})
					else nil,

				ScreenshotAnnotation = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
					FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = localizedStrings.screenshotAnnotation,
					TextSize = designTokens.Typography.BodyLarge.FontSize,
					TextColor3 = designTokens.Color.Content.Default.Color3,
					TextTransparency = designTokens.Color.Content.Default.Transparency,
					LineHeight = designTokens.LineHeight.LineHeight_120,
					LayoutOrder = if FFlagInAppBugReporterReportMenuEntry then 3 else 2,
				}),
			}),
			CommentContainer = React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, size_s.labelPadding),
				}),
				CommmentLabel = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = localizedStrings.commentLabel,
					TextSize = designTokens.Typography.BodyLarge.FontSize,
					TextColor3 = designTokens.Color.Content.Emphasis.Color3,
					TextTransparency = designTokens.Color.Content.Emphasis.Transparency,
					FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 1,
				}),
				Commment = React.createElement("Frame", {
					BorderSizePixel = 1,
					BackgroundColor3 = designTokens.Color.Surface.Surface_200.Color3,
					BackgroundTransparency = designTokens.Color.Surface.Surface_200.Transparency,
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 0),
				}, {
					UICorner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, designTokens.Radius.Small),
					}),
					UIPadding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, designTokens.Size.Size_200),
						PaddingBottom = UDim.new(0, designTokens.Size.Size_200),
						PaddingLeft = UDim.new(0, designTokens.Size.Size_200),
						PaddingRight = UDim.new(0, designTokens.Size.Size_200),
					}),
					TextBox = React.createElement("TextBox", {
						Text = commentText,
						PlaceholderText = localizedStrings.commentPlaceholder,
						PlaceholderColor3 = designTokens.Color.Content.Default.Color3,
						Size = UDim2.new(1, 0, 0, designTokens.Size.Size_2400),
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						ClearTextOnFocus = false,
						MultiLine = true,
						TextWrapped = true,
						ClipsDescendants = true,
						OverlayNativeInput = true,
						TextColor3 = designTokens.Color.Content.Emphasis.Color3,
						TextTransparency = designTokens.Color.Content.Emphasis.Transparency,
						BackgroundColor3 = designTokens.Color.Surface.Surface_200.Color3,
						BackgroundTransparency = designTokens.Color.Surface.Surface_200.Transparency,
						FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
						TextSize = designTokens.Typography.BodyLarge.FontSize,
						AutomaticSize = Enum.AutomaticSize.Y,
						BorderSizePixel = 0,
						[React.Change.Text] = onCommentTextChange,
					}),
				}),
				CharacterCount = React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = localizedStrings.commentCharacterCount,
					TextSize = designTokens.Typography.BodyLarge.FontSize,
					TextColor3 = designTokens.Color.Content.Emphasis.Color3,
					TextTransparency = designTokens.Color.Content.Emphasis.Transparency,
					FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 3,
				}),
			}),
			HelperText = if commentErrorMessage ~= nil
				then React.createElement("TextLabel", {
					Text = commentErrorMessage,
					TextTransparency = designTokens.Color.ActionAlert.Foreground.Transparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextWrapped = true,
					BackgroundTransparency = 1,
					TextColor3 = designTokens.Color.ActionAlert.Foreground.Color3,
					FontFace = normalizeFontFace(designTokens.Typography.CaptionSmall.Font),
					TextSize = designTokens.Typography.CaptionSmall.FontSize,
					LineHeight = designTokens.Typography.CaptionSmall.FontSize,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 3,
				})
				else nil,

			DeviceSummary = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				FontFace = normalizeFontFace(designTokens.Typography.BodyLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Text = localizedDeviceSummary,
				TextSize = designTokens.Typography.BodyLarge.FontSize,
				TextColor3 = designTokens.Color.Content.Muted.Color3,
				TextTransparency = designTokens.Color.Content.Muted.Transparency,
				LineHeight = designTokens.LineHeight.LineHeight_120,
				LayoutOrder = 4,
			}),
		}),
	})
end

return BugReporterModal