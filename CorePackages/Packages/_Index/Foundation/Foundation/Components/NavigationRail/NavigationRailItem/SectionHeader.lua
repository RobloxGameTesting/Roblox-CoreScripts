local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Divider = require(Foundation.Components.Divider)
local StableFadeHost = require(script.Parent.Parent.StableFadeHost)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useSectionHeaderLayout = require(script.Parent.useSectionHeaderLayout)

local function getSectionBreak(hasDivider: boolean, sectionTitle: string?, isCompact: boolean): (boolean, string?) -- 1 equivalent call inferred from this helper
	if isCompact and sectionTitle ~= nil then
		return true, nil
	end
	return hasDivider, sectionTitle
end

local function SectionTitle(props)
	local hasAnimatedTitleRowSize = props.animatedTitleRowSize ~= nil
	return React.createElement(View, {
		LayoutOrder = 2,
		Size = if hasAnimatedTitleRowSize then props.animatedTitleRowSize
			elseif props.isHeld and props.heldWidth ~= nil then UDim2.fromOffset(props.heldWidth, 0)
			else UDim2.fromScale(1, 0),
		sizeConstraint = if props.titleMinHeight ~= nil and not hasAnimatedTitleRowSize
			then { MinSize = Vector2.new(0, props.titleMinHeight) }
			else nil,

		tag = hasAnimatedTitleRowSize and "row align-y-center padding-left-medium padding-right-small clip"
			or "row align-y-center auto-y padding-left-medium padding-right-small",

		testId = `{props.testId}--section-title-row`,
	}, {
		Text = React.createElement(Text, {
			tag = "size-full-0 auto-y text-caption-medium text-align-x-left text-truncate-end content-muted",
			testId = `{props.testId}--section-title`,
			Text = props.sectionTitle,
			textStyle = if props.textTransparency ~= nil
				then props.textTransparency:map(
					function(transparency: number)
						return { Transparency = transparency }
					end
				)
				else nil,
		}),
	})
end

local function PaddedDivider(props)
	local paddingTag = props.paddingTag or "size-full-0 auto-y padding-y-small"
	local padded
	if props.transparency ~= nil then
		padded = React.createElement(StableFadeHost, {
			contentSize = Enum.AutomaticSize.Y,
			isFading = props.isFading,
			LayoutOrder = if props.dividerRevealSize == nil then 1 else nil,
			tag = paddingTag,
			testId = `{props.testId}--divider-padding`,
			transparency = props.transparency,
		}, props.divider)
	else
		padded = React.createElement(View, {
			LayoutOrder = if props.dividerRevealSize == nil then 1 else nil,
			tag = paddingTag,
			testId = `{props.testId}--divider-padding`,
		}, { Line = props.divider })
	end

	if props.dividerRevealSize == nil then
		return padded
	end
	return React.createElement(View, {
		LayoutOrder = 1,
		Size = props.dividerRevealSize,
		tag = "clip",
		testId = `{props.testId}--divider-clip`,
	}, { Padded = padded })
end

local function SectionDivider(props)
	if props.isListBreak then
		if props.isReplacementDivider and props.incomingTransparency ~= nil then
			return React.createElement(PaddedDivider, {
				divider = props.divider,
				dividerRevealSize = props.dividerRevealSize,
				isFading = props.isResizing == true,
				paddingTag = "size-full-0 auto-y",
				testId = props.testId,
				transparency = props.incomingTransparency,
			})
		end
		if props.sectionTitle ~= nil and props.breakLinePadding ~= nil then
			return React.createElement(View, {
				LayoutOrder = 1,
				padding = props.breakLinePadding,
				tag = "size-full-0 auto-y",
				testId = `{props.testId}--divider-padding`,
			}, { Line = props.divider })
		end
		return props.divider
	end
	return React.createElement(PaddedDivider, {
		divider = props.divider,
		dividerRevealSize = if props.isReplacementDivider then props.dividerRevealSize else nil,
		isFading = props.isResizing == true,
		testId = props.testId,
		transparency = if props.isReplacementDivider then props.incomingTransparency else nil,
	})
end

local function SectionHeader(props)
	local isHeld = props.isHeld
	local heldWidth = props.heldWidth
	local isListBreak = props.isListBreak == true

	local sectionHeaderLayout = useSectionHeaderLayout(
		props.collapseProgress,
		props.railWidth,
		isHeld,
		heldWidth,
		not isListBreak,
		isListBreak
	)
	local sectionPadding = if isListBreak then sectionHeaderLayout.sectionPadding else nil

	local sectionBreak, sectionTitle = getSectionBreak(props.hasDivider, props.sectionTitle, props.isCompact) -- inferred equivalent call

	local isReplacementDivider = props.sectionTitle ~= nil and not props.hasDivider

	local v = sectionBreak or isReplacementDivider and (props.isTargetCollapsed == true or props.isResizing == true)
	if not v and sectionTitle == nil then
		return nil
	end

	local props2 = {
		breakLinePadding = sectionPadding,
		divider = React.createElement(Divider, {
			LayoutOrder = 1,
			testId = if props.hasDivider then `{props.testId}--divider` else `{props.testId}--section-divider`,
		}),
		dividerRevealSize = sectionHeaderLayout.dividerRevealSize,
		incomingTransparency = sectionHeaderLayout.incomingTransparency,
		isListBreak = isListBreak,
		isReplacementDivider = isReplacementDivider,
		isResizing = props.isResizing,
		sectionTitle = props.sectionTitle,
		testId = props.testId,
	}

	local testId = if props.sectionTitle ~= nil then `{props.testId}--section` else nil
	local children = {
		Divider = if v then React.createElement(SectionDivider, props2) else nil,
		Title = if sectionTitle ~= nil
			then React.createElement(SectionTitle, {
				animatedTitleRowSize = sectionHeaderLayout.titleSize,
				heldWidth = heldWidth,
				isHeld = isHeld,
				sectionTitle = sectionTitle,
				testId = props.testId,
				textTransparency = props.collapseProgress,
				titleMinHeight = sectionHeaderLayout.titleMinHeight,
			})
			else nil,
	}

	return React.createElement(View, {
		tag = {
			["col size-full-0 auto-y clip"] = true,
			["padding-bottom-small"] = not isListBreak and props.sectionTitle == nil,
		},
		padding = if not isListBreak and props.sectionTitle ~= nil then sectionHeaderLayout.sectionPadding else nil,
		LayoutOrder = props.LayoutOrder,
		testId = testId,
	}, children)
end

return SectionHeader