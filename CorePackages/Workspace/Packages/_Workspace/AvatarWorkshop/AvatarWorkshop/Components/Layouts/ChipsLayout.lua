local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local ItemSlotsLayoutContext = require(script.Parent.ItemSlotsLayoutContext)
local useSlidingOffset = require(script.Parent.useSlidingOffset)

local v = 0

local function ChipsLayout(props)
	local activeChipId = props.activeChipId
	local onChipActivated = props.onChipActivated

	local itemSlotsLayout = React.useContext(ItemSlotsLayoutContext)
	local ref = React.useRef(nil)
	local tokens = useTokens()
	local state, setState = React.useState(v)
	local yOffset = state + tokens.Padding.Medium * 2

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local y = guiObject.AbsoluteSize.Y
		if y == 0 then
			return
		end
		v = y
		setState(y)
	end, {})

	local isRowHidden = itemSlotsLayout.isRowHidden
	useSlidingOffset(ref, if isRowHidden then 0 else itemSlotsLayout.contentInsetTop, isRowHidden)

	local contentInsetTop = itemSlotsLayout.contentInsetTop + yOffset
	local onContentScrolled = itemSlotsLayout.onContentScrolled
	local showRow = itemSlotsLayout.showRow

	React.useEffect(function()
		showRow()
	end, { activeChipId, showRow })
	local value = React.useMemo(function()
		return {
			contentInsetTop = contentInsetTop,
			isRowHidden = isRowHidden,
			onContentScrolled = onContentScrolled,
			showRow = showRow,
		}
	end, { contentInsetTop, isRowHidden, onContentScrolled, showRow })

	local chips = React.useMemo(function()
		local result = {}
		for k, chip in props.chips do
			local id = chip.id
			result[k] = {
				text = chip.text,
				isChecked = id == activeChipId,
				onActivated = function()
					onChipActivated(id)
				end,
			}
		end
		return result
	end, { props.chips, activeChipId, onChipActivated })

	return React.createElement(
		Foundation.View,
		{ tag = "size-full clip" },
		{
			ContentContainer = React.createElement(
				Foundation.View,
				{ tag = "size-full padding-x-medium", ZIndex = 1 },
				{
					Provider = React.createElement(ItemSlotsLayoutContext.Provider, {
						value = value,
					}, props.children),
				}
			),
			ChipsContainer = React.createElement(Foundation.View, {
				tag = "padding-medium bg-surface-100",
				Size = UDim2.new(1, 0, 0, yOffset),
				ZIndex = 2,
				ref = ref,
			}, {
				ChipsMeasure = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y",
					onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				}, {
					Chips = React.createElement(Foundation.ChipGroup, { chips = chips }),
				}),
			}),
		}
	)
end

return ChipsLayout