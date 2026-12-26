local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local FFlagExpChatIdentityDisplayColor = require(ChatUIPrimitives.Flags.FFlagExpChatIdentityDisplayColor)
local FFlagExpChatMessageListScrollParity = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListScrollParity)

local text = FFlagExpChatIdentityDisplayColor and "" or " content-default"
local Keys = Responsive.Keys
local getMinWidthFor = Responsive.BreakpointConfig.getMinWidthFor

local list = {
	{ Key = Keys.Large, minWidth = getMinWidthFor(Keys.Large) },
	{ Key = Keys.Medium, minWidth = getMinWidthFor(Keys.Medium) },
	{ Key = "Regular", minWidth = 480 },
	{ Key = "Compact", minWidth = 1 },
}
local currents = {
	[Keys.Large] = { density = "regular", widthUnits = 3 },
	[Keys.Medium] = { density = "regular", widthUnits = 2 },
	Regular = { density = "regular", widthUnits = 1 },
	Compact = {
		density = "compact",
		widthUnits = 1,
	},
}
local context = React.createContext(nil)

local function useMeasured()
	local responsive = Responsive.useResponsive(list)
	local ref = React.useRef(nil)
	local current = currents[responsive]
	if current ~= nil then
		ref.current = current
	end
	return ref.current
end

local function toFontStyle(data) -- 4 equivalent calls inferred from this helper
	return {
		Font = data.Font,
		FontSize = data.FontSize,
		LineHeight = data.LineHeight,
	}
end

local function getLineHeight(fontStyle): number -- 2 equivalent calls inferred from this helper
	return math.round(fontStyle.FontSize * fontStyle.LineHeight)
end

local function resolve(density: string, p: number, tokens)
	local isCompact = density == "compact"
	local paddingX = if isCompact then tokens.Padding.Small else tokens.Padding.Medium

	local maxWidth = tokens.Size.Size_3000 * (isCompact and 2 or p)
	local contentMaxWidth = math.max(0, maxWidth - paddingX * 2)

	local fontStyle = toFontStyle(if isCompact then tokens.Typography.CaptionSmall else tokens.Typography.BodyMedium) -- inferred equivalent call
	local size_100 = tokens.Size.Size_100
	return {
		density = density,
		bubble = {
			paddingX = paddingX,
			paddingY = if isCompact then tokens.Padding.XSmall else tokens.Padding.Small,

			minHeight = if isCompact then 0 else tokens.Size.Size_1000,
			cornerRadius = if isCompact then tokens.Size.Size_350 else tokens.Size.Size_500,
			maxWidth = maxWidth,
			contentMaxWidth = contentMaxWidth,
			fontStyle = toFontStyle(if isCompact then tokens.Typography.BodySmall else tokens.Typography.BodyLarge), -- inferred equivalent call
		},
		avatar = {
			tag = {
				["size-500-500"] = isCompact,
				["size-700-700"] = not isCompact,
			},
		},
		row = {
			tag = {
				["padding-x-small"] = isCompact,
				["padding-x-medium"] = not isCompact,
			},
		},
		username = {
			tag = {
				["padding-left-small text-caption-small"] = isCompact,
				["padding-left-medium text-caption-medium"] = not isCompact,
			},
		},
		timestamp = {
			tag = {
				["padding-top-small text-caption-small"] = isCompact,
				["text-body-large"] = not isCompact,
			},
		},
		system = {
			tag = {
				["padding-top-medium text-caption-small"] = isCompact,
				["padding-bottom-xsmall padding-top-large text-caption-medium"] = not isCompact,
			},
		},
		reply = {
			fontStyle = fontStyle,
			markerWidth = size_100,
			textMaxWidth = math.max(0, contentMaxWidth - size_100 - tokens.Gap.Small),
			textMaxHeight = math.ceil(fontStyle.FontSize * fontStyle.LineHeight * 3),
			leftLabelTag = {
				["padding-left-small text-align-x-left text-caption-small"] = isCompact,
				["padding-left-medium text-align-x-left text-caption-medium"] = not isCompact,
			},
			rightLabelTag = {
				["padding-right-small text-align-x-right text-caption-small"] = isCompact,
				["padding-right-medium text-align-x-right text-caption-medium"] = not isCompact,
			},
		},
		discussion = {
			frameTag = isCompact and "col size-full-0 auto-y padding-x-small"
				or "col size-full-0 auto-y padding-x-medium",

			headRowTag = isCompact and "row align-x-left align-y-top size-full-0 auto-y gap-small padding-top-medium"
				or "row align-x-left align-y-top size-full-0 auto-y gap-medium padding-top-large",

			continuationRowTag = isCompact
				and "row align-x-left align-y-top size-full-0 auto-y gap-small padding-top-xxsmall"
				or "row align-x-left align-y-top size-full-0 auto-y gap-medium padding-top-xxsmall",

			gutterTag = isCompact and "size-600-0" or "size-800-0",
			avatarTag = isCompact and "size-600-600" or "size-800-800",
			columnTag = "col grow size-0 auto-y gap-xsmall",
			topLineTag = "row align-y-center size-full-0 auto-y gap-xsmall",
			nameTag = if isCompact
				then "auto-xy text-align-x-left text-caption-small" .. text
				else "auto-xy text-align-x-left text-caption-large" .. text,
			timestampTag = isCompact and "auto-xy padding-x-xsmall text-caption-small content-muted"
				or "auto-xy padding-x-xsmall text-body-small content-muted",

			estimatedRowHeight = (if isCompact then tokens.Padding.Medium else tokens.Padding.Large)
				+ getLineHeight(toFontStyle(if isCompact then tokens.Typography.CaptionSmall else tokens.Typography.CaptionLarge)) -- inferred equivalent call
				+ tokens.Gap.XSmall
				+ getLineHeight(toFontStyle(tokens.Typography.BodyLarge)), -- inferred equivalent call
		},
		list = {
			scrollBarThickness = if isCompact then (if FFlagExpChatMessageListScrollParity then 8 else 4) else 12,

			scrollBarInset = if FFlagExpChatMessageListScrollParity
				then Enum.ScrollBarInset.Always
				else Enum.ScrollBarInset.ScrollBar,
			scrollBarColor = if FFlagExpChatMessageListScrollParity then tokens.Color.Shift.Shift_400.Color3 else nil,
		},
	}
end

local function useResolvedSizing(density: string, p: number)
	local tokens = Foundation.Hooks.useTokens()
	return React.useMemo(function()
		return resolve(density, p, tokens)
	end, { density, p, tokens })
end

local function useSizing()
	local context2 = React.useContext(context)
	local resolvedSizing = useResolvedSizing("regular", 1)
	return if context2 ~= nil then context2 else resolvedSizing
end

local function SizingProvider(props)
	local resolvedSizing = useResolvedSizing(props.density, props.widthUnits or 1)
	return React.createElement(context.Provider, { value = resolvedSizing }, props.children)
end

return {
	Context = context,
	Provider = SizingProvider,
	COMPACT_BELOW_WIDTH = 480,
	resolve = resolve,
	useMeasured = useMeasured,
	useResolvedSizing = useResolvedSizing,
	useSizing = useSizing,
}