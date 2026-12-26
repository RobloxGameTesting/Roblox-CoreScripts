local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local InputLabel = require(parent.InputLabel)
local HelperText = require(parent.HelperText)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local ImagesTypes = require(parent2.ImageSet.ImagesTypes)

local useStyle = require(parent3.Core.Style.useStyle)
local useCursor = require(parent3.App.SelectionCursor.useCursor)
local UIBloxConfig = require(parent3.UIBloxConfig)

local v = { width = UDim.new(0, 400) }

local function TextField(props)
	local style = useStyle()
	local tokens = style.Tokens

	local ref = React.useRef(nil)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local thick = tokens.Stroke.Thick
	local size_400 = tokens.Size.Size_400

	local standard = tokens.Stroke.Standard
	local v2 = math.ceil(standard) * 2
	local strokeThick = tokens.Stroke.Thick
	local v3 = math.ceil(strokeThick) * 2

	local selectionImageObject = useCursor(UDim.new(0, tokens.Radius.Medium), thick, thick)
	local selectionImageObject2 = useCursor(UDim.new(0.5), size_400 / 2, thick)

	local width = if props.width ~= nil then props.width else v.width

	local function canUseTextInputType() -- 1 equivalent call inferred from this helper
		local success, result = pcall(function()
			local CoreGui = game:GetService("CoreGui")
			local _name = CoreGui.Name
			return CoreGui
		end)
		return success and result ~= nil
	end

	local function getTextBoxWidthOffset() -- 1 equivalent call inferred from this helper
		local textBoxWidthOffset = 0
		if props.iconLeading then
			textBoxWidthOffset -= size_400
			textBoxWidthOffset -= tokens.Gap.Small * 2
		end
		if props.iconButton then
			textBoxWidthOffset -= size_400
			textBoxWidthOffset -= tokens.Gap.Small * 2
		end
		return textBoxWidthOffset
	end

	local function onTextChange(guiObject)
		if guiObject == nil then
			props.onChange("")
		else
			props.onChange(guiObject.Text)
		end
	end

	local function onFocusGained()
		if props.disabled and ref.current then
			ref.current:ReleaseFocus()
		else
			setState2(true)
			if props.onFocusGained then
				props.onFocusGained()
			end
		end
	end

	local function onFocusLost()
		setState2(false)
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(width, UDim.new(0, 0)),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
	}, {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Size.Size_100),
		}),

		InputLabel = if props.label
			then React.createElement(InputLabel, {
				text = props.label,
				required = props.required,
				LayoutOrder = 1,
			})
			else nil,

		InputCanvas = React.createElement("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_1200),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			GroupTransparency = if props.disabled then 0.68 else 0,
		}, {
			Input = React.createElement("ImageButton", {
				Size = UDim2.new(1, -v2, 1, -v2),
				Position = UDim2.new(0, v2 / 2, 0, v2 / 2),
				BackgroundTransparency = 1,
				Selectable = not props.disabled,
				Image = "",
				SelectionImageObject = selectionImageObject,
				[React.Event.Activated] = function()
					if ref.current then
						ref.current:CaptureFocus()
					end
				end,
				[React.Event.MouseEnter] = function()
					setState(true)
				end,
				[React.Event.MouseLeave] = function()
					setState(false)
				end,
			}, {
				Corner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Medium),
				}),

				Border = React.createElement("UIStroke", {
					Color = if props.error
						then tokens.Color.ActionAlert.Border.Color3
						else tokens.Color.Stroke.Emphasis.Color3,
					Transparency = if props.error
						then tokens.Color.ActionAlert.Border.Transparency
						elseif state2 then 0
						else tokens.Color.Stroke.Emphasis.Transparency,
					Thickness = standard,
				}),

				BorderFrame = React.createElement("Frame", {
					Size = UDim2.new(1, -v3, 1, -v3),
					Position = UDim2.new(0, v3 / 2, 0, v3 / 2),
					BackgroundTransparency = 1,
				}, {
					Corner = React.createElement("UICorner", {
						CornerRadius = UDim.new(0, tokens.Radius.Medium - v3 / 2),
					}),

					Focus = if not props.disabled and (state or state2)
						then React.createElement("UIStroke", {
							Color = tokens.Color.Stroke.Emphasis.Color3,
							Transparency = 0.88,
							Thickness = strokeThick,
						})
						else nil,

					Padding = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, tokens.Size.Size_300),
						PaddingRight = UDim.new(0, tokens.Size.Size_300),
					}),

					Layout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, tokens.Gap.Small * 2),
					}),

					IconLeading = if props.iconLeading
						then React.createElement(ImageSetComponent.Label, {
							BackgroundTransparency = 1,
							Image = props.iconLeading,
							Size = UDim2.new(0, size_400, 0, size_400),
							ImageColor3 = tokens.Color.Content.Muted.Color3,
							ImageTransparency = tokens.Color.Content.Muted.Transparency,
							LayoutOrder = 1,
						})
						else nil,

					TextBox = React.createElement("TextBox", {
						ref = ref,
						Text = props.text,
						TextInputType = canUseTextInputType() and props.textInputType or nil, -- inferred equivalent call
						ClearTextOnFocus = false,
						Size = UDim2.new(1, getTextBoxWidthOffset(), 1, 0), -- inferred equivalent call
						TextEditable = not props.disabled,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
						OpenTypeFeatures = if UIBloxConfig.enableOpenTypeSupport and props.openTypeFeatures
							then props.openTypeFeatures
							else nil,

						TextSize = tokens.Typography.BodyLarge.FontSize,
						LineHeight = 1,
						TextColor3 = tokens.Color.Content.Emphasis.Color3,
						TextTransparency = tokens.Color.Content.Emphasis.Transparency,
						PlaceholderText = props.placeholder,
						PlaceholderColor3 = tokens.Color.Content.Default.Color3,
						ClipsDescendants = true,
						Selectable = false,
						LayoutOrder = 2,

						[React.Event.Focused] = onFocusGained,
						[React.Event.FocusLost] = onFocusLost,
						[React.Change.Text] = onTextChange,
					}),

					IconButton = if props.iconButton
						then React.createElement(ImageSetComponent.Button, {
							BackgroundTransparency = 1,
							Image = props.iconButton,
							Size = UDim2.new(0, size_400, 0, size_400),
							ImageColor3 = tokens.Color.Content.Muted.Color3,
							Selectable = not props.disabled,
							SelectionImageObject = selectionImageObject2,
							LayoutOrder = 3,

							[React.Event.Activated] = if not props.disabled then props.onButtonPress else nil,
						})
						else nil,
				}),
			}),
		}),

		HelperText = if props.hint
			then React.createElement(HelperText, {
				text = props.hint,
				error = props.error,
				LayoutOrder = 3,
			})
			else nil,
	})
end

return TextField