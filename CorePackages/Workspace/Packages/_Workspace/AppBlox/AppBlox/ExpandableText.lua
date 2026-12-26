local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Text = Foundation.Text
local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local useProperty = require(parent.GuiObjectUtils).useProperty
local useTokens = Foundation.Hooks.useTokens
local SignalsReact = require(parent.SignalsReact)
local TextSize = require(parent.TextSize)
local Cryo = require(parent.Cryo)

local v = { Selectable = true }
local function fn() end

local v2 = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function getCompactLineMeasureText(compactNumberOfLines: number): string
	if compactNumberOfLines <= 0 then
		return ""
	end
	local list = {}
	for _ = 1, compactNumberOfLines do
		table.insert(list, "A")
	end
	return table.concat(list, "\n")
end

local function calculateBlankLineAdjustedHeight(y: number, compactNumberOfLines: number, y2: number, y3: number): number -- 1 equivalent call inferred from this helper
	local v = if compactNumberOfLines > 0 and y > 0 then y / compactNumberOfLines else 0
	if v > 0 and y2 > 0 and math.floor(y2 / v + 0.5) + 1 == compactNumberOfLines then
		local sum = y + v
		if sum < y3 then
			return math.ceil(sum)
		end
	end

	return y
end

local function ExpandableText(props)
	local text = (props.text or ""):gsub("[\r\n]+$", "")
	local signalState = SignalsReact.useSignalState(function(p)
		return TextSize.getTextSizeStore(p).getTextSizeOffset(p)
	end)
	local tokens = useTokens()

	local fontStyle = props.fontStyle or tokens.Typography.CaptionLarge
	local joined = Cryo.Dictionary.join(fontStyle, {
		FontSize = fontStyle.FontSize + signalState,
	})

	local textStyle = props.textStyle or tokens.Color.Content.Default
	local compactNumberOfLines = props.compactNumberOfLines or 3

	local pressedTextStyle = props.pressedTextStyle or tokens.Color.Content.Muted
	local state, setState = React.useBinding(ControlState.Default)
	local mapped = state:map(function(value: string)
		if value == ControlState.Pressed or value == ControlState.SelectedPressed then
			return pressedTextStyle
		end
		return textStyle
	end)

	local state2, setState2 = React.useState(props.expandedInitially or false)

	local onActivated = React.useCallback(function()
		setState2(function(flag): boolean
			local flag2 = not flag
			if props.onExpandChanged then
				props.onExpandChanged(flag2)
			end
			return flag2
		end)
	end, { props.onExpandChanged })

	local localization = useLocalization({
		moreText = "CommonUI.Features.Action.MoreLowercase",
		lessText = "CommonUI.Features.Action.LessLowercase",
	})

	local ref = React.useRef(nil)
	local property = useProperty(ref, "AbsoluteSize")
	local ref2 = React.useRef(nil)
	local property2 = useProperty(ref2, "AbsoluteSize")
	local ref3 = React.useRef(nil)
	local property3 = useProperty(ref3, "AbsoluteSize")

	local v3 = property and property.X > 0
	local y = property3 and property3.Y or 0
	local y2 = property2 and property2.Y or 0
	local v4 = y2

	local ref4 = React.useRef(nil)
	local property4 = useProperty(ref4, "AbsoluteSize")

	local text2 = React.useMemo(function(): string?
		if not props.avoidBlankLineClip then
			return nil
		end
		local result = text:find("\n\n")
		if not result then
			return nil
		end
		return text:sub(1, result - 1)
	end, { text, props.avoidBlankLineClip })

	if text2 then
		v4 = calculateBlankLineAdjustedHeight(y2, compactNumberOfLines, property4 and property4.Y or 0, y) -- inferred equivalent call
	end

	local flag = not props.expandedInitially and y > v4 + 1
	local v5 = state2 or not flag

	local v6 = y
	local text3 = localization.lessText

	if flag and not state2 then
		v6 = v4
		text3 = localization.moreText
	end

	if text == "" then
		return nil
	end

	local v7
	if v5 then
		v7 = {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}
	else
		v7 = {
			Size = UDim2.new(1, 0, 0, math.ceil(v6)),
		}
	end

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		selection = if props.selectable ~= false then v else nil,
		onActivated = if props.selectable ~= false then fn else nil,
		stateLayer = if props.selectable ~= false then v2 else nil,
		ref = ref,
	}, {
		TextContent = if v3 and (v5 or v6 > 0)
			then React.createElement(
				Text,
				Cryo.Dictionary.join({
					LayoutOrder = 1,
					Text = text,
					fontStyle = joined,
					textStyle = if flag then mapped else textStyle,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ClipsDescendants = if flag then not state2 else nil,
					onActivated = if flag then onActivated else nil,
					onStateChanged = if flag then setState else nil,
					selection = if flag then { Selectable = false } else nil,
					stateLayer = if flag then v2 else nil,
				}, v7)
			)
			else nil,

		ToggleExpandButton = if flag
			then React.createElement(Text, {
				LayoutOrder = 2,
				tag = "auto-xy radius-small",
				Text = `<u><b>{text3}</b></u>`,
				fontStyle = joined,
				textStyle = tokens.Color.Content.Emphasis,
				onActivated = onActivated,
				RichText = true,
			})
			else nil,

		CompactTextMeasure = React.createElement(Text, {
			Visible = false,
			IgnoreLayout = true,
			ref = ref2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3,
			Text = getCompactLineMeasureText(compactNumberOfLines),
			fontStyle = joined,
			textStyle = textStyle,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}),

		FullTextMeasure = React.createElement(Text, {
			Visible = false,
			IgnoreLayout = true,
			ref = ref3,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 4,
			Text = text,
			fontStyle = joined,
			textStyle = textStyle,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}),

		PrefixMeasure = if text2
			then React.createElement(Text, {
				Visible = false,
				IgnoreLayout = true,
				ref = ref4,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 5,
				Text = text2,
				fontStyle = joined,
				textColor = nil,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
			})
			else nil,
	})
end

return React.memo(ExpandableText)