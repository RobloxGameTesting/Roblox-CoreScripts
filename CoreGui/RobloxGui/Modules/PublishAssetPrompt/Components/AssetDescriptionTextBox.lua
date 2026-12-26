local CorePackages = game:GetService("CorePackages")
local PublishAssetPrompt = script:FindFirstAncestor("PublishAssetPrompt")
local FFlagUseSignalsForPublishAssetPrompt = require(PublishAssetPrompt.Flags.FFlagUseSignalsForPublishAssetPrompt)
local connectIECPromptWrapper = require(PublishAssetPrompt.connectIECPromptWrapper)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local Focusable = RoactGamepad.Focusable

local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local withStyle = UIBlox.Style.withStyle
local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local FFlagPublishAssetPromptHandleInvalidUtf8 = require(script.Parent.Parent.Flags.FFlagPublishAssetPromptHandleInvalidUtf8)

local component_assetscircle_17_stroke_1 = Images["component_assets/circle_17_stroke_1"]
local rect = Rect.new(8, 8, 8, 8)

local AssetDescriptionTextBox = Roact.PureComponent:extend("AssetDescriptionTextBox")

AssetDescriptionTextBox.validateProps = t.strictInterface({
	Size = t.optional(t.UDim2),
	Position = t.optional(t.UDim2),
	onAssetDescriptionUpdated = t.callback,
	descriptionTextBoxRef = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	assetType = t.optional(t.enum(Enum.AssetType)),
	defaultDescription = t.optional(t.string),
})

local function getStringLength(p: string) -- 3 equivalent calls inferred from this helper
	local result = utf8.len(utf8.nfcnormalize(p))
	if result == nil then
		return 0
	end
	return result
end

local function isDescriptionTooLong(p: string, p2: number): boolean
	return getStringLength(p) > p2 -- inferred equivalent call
end

function AssetDescriptionTextBox:init()
	self:setState({
		lastValidDescription = FFlagPublishAssetPromptHandleInvalidUtf8 and self.props.defaultDescription or "",

		assetDescription = self.props.defaultDescription or "",
		descriptionLength = 0,
		scrollingFrameHeight = 100,
		canvasHeight = 100,
		canvasPosition = 0,
		cursorPosition = 0,
		textBoxWidth = 100,
	})

	self.wasInitiallyFocused = false

	function self.tryFocusTextBox()
		if self.wasInitiallyFocused then
			return
		end

		local value = self.props.descriptionTextBoxRef:getValue()
		if value and value:IsDescendantOf(game) then
			value:CaptureFocus()
			self.wasInitiallyFocused = true
		end
	end
end

function AssetDescriptionTextBox:calculateNeedsRescroll(data, captionBody)
	if self.state.cursorPosition == -1 then
		return
	end

	local assetDescription = self.state.assetDescription or ""
	local text = assetDescription:sub(1, self.state.cursorPosition - 1)
	local product = captionBody.RelativeSize * data.Font.BaseSize
	local vector2 = Vector2.new(self.state.textBoxWidth, 10000)
	local textSize = GetTextSize(text, product, data.Tokens.Typography.BodySmall.Font, vector2, {
		addTemporaryPadding = false,
	})
	if textSize.Y > self.state.scrollingFrameHeight + self.state.canvasPosition then
		self:setState({
			canvasPosition = textSize.Y - self.state.scrollingFrameHeight,
		})
	elseif textSize.Y - product < self.state.canvasPosition then
		self:setState({
			canvasPosition = textSize.Y - product,
		})
	end
end

function AssetDescriptionTextBox:onTextChanged(guiObject, data, captionBody)
	local text = guiObject.Text

	local v = FFlagPublishAssetPromptHandleInvalidUtf8 and utf8.len(text) == nil

	local lastValidDescription = self.state.lastValidDescription

	if v or getStringLength(text) > 1000 then -- inferred equivalent call
		text = lastValidDescription
		guiObject.Text = text
	else
		lastValidDescription = guiObject.Text
	end
	local stringLength = getStringLength(text) -- inferred equivalent call
	local product = captionBody.RelativeSize * data.Font.BaseSize
	local vector2 = Vector2.new(self.state.textBoxWidth, 10000)
	local textSize = GetTextSize(text, product, data.Tokens.Typography.BodySmall.Font, vector2, {
		addTemporaryPadding = false,
	})
	self:setState({
		lastValidDescription = lastValidDescription,
		assetDescription = text,
		descriptionLength = stringLength,
		canvasHeight = math.max(100, textSize.Y),
	})

	self.props.onAssetDescriptionUpdated(text)
end

function AssetDescriptionTextBox:renderWithProviders(data, callback)
	local font = data.Font
	local captionBody = font.CaptionBody
	local theme = data.Theme

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = self.props.Size,
		Position = self.props.Position,
	}, {
		TextboxContainer = Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,
			Image = component_assetscircle_17_stroke_1,
			ImageColor3 = theme.UIDefault.Color,
			ImageTransparency = theme.UIDefault.Transparency,
			LayoutOrder = 1,
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 0, 1, -15),
			SliceCenter = rect,
		}, {
			ScrollingFrame = Roact.createElement("ScrollingFrame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				CanvasPosition = Vector2.new(0, self.state.canvasPosition),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 12,
				BorderSizePixel = 0,

				[Roact.Change.CanvasPosition] = function(scrollingFrame)
					self:setState({ canvasPosition = scrollingFrame.CanvasPosition.Y })
				end,

				[Roact.Change.AbsoluteSize] = function(guiObject)
					self:setState({ scrollingFrameHeight = guiObject.AbsoluteSize.Y })
					self:calculateNeedsRescroll(data, captionBody)
				end,
			}, {
				Textbox = Roact.createElement(Focusable.TextBox, {
					Text = self.state.assetDescription,
					BackgroundTransparency = 1,
					ClearTextOnFocus = false,
					FontFace = normalizeFontFace(data.Tokens.Typography.TitleLarge.Font),
					TextSize = font.BaseSize * captionBody.RelativeSize,
					PlaceholderColor3 = theme.PlaceHolder.Color,
					PlaceholderText = RobloxTranslator:FormatByKey(
						"CoreScripts.PublishAssetPrompt.AssetDescriptionPlaceholder"
					),
					Position = UDim2.fromOffset(6, 0),
					Size = UDim2.new(1, -24, 0, self.state.canvasHeight),
					MultiLine = true,
					TextColor3 = theme.TextDefault.Color,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					OverlayNativeInput = true,
					NextSelectionUp = self.props.NextSelectionUp,
					[Roact.Change.TextFits] = self.onTextFitsChanged,
					SelectionImageObject = callback(CursorKind.InputFields),

					[Roact.Ref] = self.props.descriptionTextBoxRef,
					[Roact.Event.AncestryChanged] = self.tryFocusTextBox,

					[Roact.Change.Text] = function(guiObject)
						self:onTextChanged(guiObject, data, captionBody)
					end,

					[Roact.Change.AbsoluteSize] = function(guiObject)
						self:setState({ textBoxWidth = guiObject.AbsoluteSize.X })
						self:calculateNeedsRescroll(data, captionBody)
					end,

					[Roact.Change.CursorPosition] = function(p)
						self:setState({ cursorPosition = p.CursorPosition })
						self:calculateNeedsRescroll(data, captionBody)
					end,
				}),
			}),
		}),

		LengthDisplay = if self.state.descriptionLength / 1000 > 0.9
			then Roact.createElement("TextLabel", {
				Size = UDim2.new(1, 0, 0, 15),
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.fromScale(1, 1),
				Text = self.state.descriptionLength .. "/" .. 1000,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = theme.TextDefault.Color,
				BackgroundTransparency = 1,
			})
			else nil,
	})
end

function AssetDescriptionTextBox:render()
	return withStyle(function(data)
		return withSelectionCursorProvider(function(callback)
			return self:renderWithProviders(data, callback)
		end)
	end)
end

function AssetDescriptionTextBox:didMount()
	self.tryFocusTextBox()
end

local function mapStateToProps(props)
	return { assetType = props.promptRequest.promptInfo.assetType }
end

local function mapSignalsToProps(props, p)
	return { assetType = props.getAssetType(p) }
end

if FFlagUseSignalsForPublishAssetPrompt then
	return (connectIECPromptWrapper(mapSignalsToProps)(AssetDescriptionTextBox))
end
return (RoactRodux.connect(mapStateToProps)(AssetDescriptionTextBox))