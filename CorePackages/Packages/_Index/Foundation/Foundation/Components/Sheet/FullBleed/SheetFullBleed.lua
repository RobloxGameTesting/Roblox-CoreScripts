local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local Flags = require(Foundation.Utility.Flags)
local devAssert = require(Foundation.Utility.devAssert)
local withDefaults = require(Foundation.Utility.withDefaults)

local Sheet = script:FindFirstAncestor("Sheet")
local SheetContext = require(Sheet.SheetContext)

local options = {
	height = UDim.new(1, 0),
	sticky = false,
}

local function SheetFullBleed(p, ref)
	local result = withDefaults(p, options)
	local sheet = React.useContext(SheetContext)

	local setFullBleedHeight = sheet.setFullBleedHeight
	local fullBleedHeight = sheet.fullBleedHeight
	local innerScrollY = sheet.innerScrollY
	local hasHeader = sheet.hasHeader
	local hasRadius = sheet.hasRadius
	local testId = sheet.testId
	assert(setFullBleedHeight and hasHeader and testId, "SheetFullBleed must be used within a Sheet")

	React.useEffect(function()
		if Flags.FoundationDevOnlyPropAsserts then
			devAssert(
				not (result.sticky and hasHeader:getValue()),
				"Sheet.FullBleed with sticky=true is unsupported when used with Sheet.Header"
			)
		else
			assert(
				not (result.sticky and hasHeader:getValue()),
				"Sheet.FullBleed with sticky=true is unsupported when used with Sheet.Header"
			)
		end
	end, { result.sticky, hasHeader })

	local callback = React.useCallback(function(guiObject)
		setFullBleedHeight(guiObject.AbsoluteSize.Y)
	end, {})

	React.useEffect(function()
		return function()
			setFullBleedHeight(0)
		end
	end, {})

	local udim = UDim2.new(1, 0, result.height.Scale, result.height.Offset)

	local size
	if result.sticky then
		size = udim
	elseif innerScrollY and fullBleedHeight then
		size = React.joinBindings({
			scrollY = innerScrollY,
			height = fullBleedHeight,
		}):map(function(value): UDim2
			if value.height == 0 then
				return UDim2.fromScale(1, 1)
			end
			local yOffset = math.max(0, value.height - value.scrollY)
			return UDim2.new(1, 0, 0, yOffset)
		end)
	end

	local children = {
		Image = React.createElement(Image, {
			Image = result.media,
			imageStyle = result.mediaStyle,
			backgroundStyle = result.backgroundStyle,
			aspectRatio = result.aspectRatio,
			tag = hasRadius and "radius-top-large" or nil,

			onAbsoluteSizeChanged = if not result.sticky then callback else nil,
			Size = udim,
			ZIndex = 0,
		}),
		Content = if result.children
			then React.createElement(View, {
				aspectRatio = result.aspectRatio,
				Size = udim,
				ZIndex = 2,
			}, result.children)
			else nil,
	}

	local children2 = React.createElement(
		View,
		{
			Size = size,
			aspectRatio = if result.sticky then result.aspectRatio else nil,
			LayoutOrder = if result.sticky then Constants.MIN_LAYOUT_ORDER else nil,
			ClipsDescendants = true,
			ZIndex = 2,
			testId = `{testId}--full-bleed`,
			ref = ref,
		},
		if not result.sticky and result.aspectRatio then React.createElement(View, {
			Size = UDim2.new(1, 0, 0, 9999),
			aspectRatio = result.aspectRatio,
		}, children) else children
	)

	if not result.sticky then
		return React.createElement("Folder", nil, children2)
	end

	return children2
end

return React.memo(React.forwardRef(SheetFullBleed))