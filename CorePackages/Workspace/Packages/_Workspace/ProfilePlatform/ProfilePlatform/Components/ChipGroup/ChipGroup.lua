local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Types = require(ProfilePlatform.Common.Types)

local Chip = Foundation.Chip
local View = Foundation.View

local udim = UDim2.new(1, 0, 0, 32)

function ChipGroup(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(0)
	local scrollingEnabled, setScrollingEnabled = React.useState(false)

	React.useEffect(function()
		if props.scrollingEnabledOverride ~= nil then
			setScrollingEnabled(props.scrollingEnabledOverride)
		else
			setScrollingEnabled(state > state2)
		end
	end, { state, state2, props.scrollingEnabledOverride })

	local children = React.useMemo(function()
		local children = {}

		for i, chip in ipairs(props.chips) do
			local text = chip.text
			if chip.count then
				text = `{chip.count} {chip.text}`
			end

			local props2 = {
				text = text,
				onActivated = chip.onActivated,
				isDisabled = chip.isDisabled or false,
				isChecked = false,
				LayoutOrder = chip.layoutOrder or i,
				size = chip.size or "Medium",
				leading = chip.leading,
				trailing = chip.trailing,
				testId = chip.testId,
			}
			children[i] = React.createElement(Chip, props2)
		end

		return children
	end, { props.chips })

	local callback = React.useCallback(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, {})

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	if #props.chips == 0 then
		return nil
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = props.size or udim,
	}, {
		DynamicScrollingFrame = React.createElement("ScrollingFrame", {
			ref = ref,
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			CanvasSize = props.size or udim,
			ClipsDescendants = false,
			ElasticBehavior = Enum.ElasticBehavior.Always,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollingEnabled = scrollingEnabled,
			Selectable = false,
			Size = props.size or udim,
			ZIndex = 1,
			[React.Change.AbsoluteSize] = callback,
		}, {
			ChipRow = React.createElement(View, {
				ref = ref2,
				tag = "row gap-small auto-y size-full-0",
				AutomaticSize = Enum.AutomaticSize.X,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
			}, table.unpack(children)),
		}),
	})
end

return ChipGroup