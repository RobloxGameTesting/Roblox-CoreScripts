local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Icon = require(Foundation.Components.Icon)
local PaneItem = require(script.Parent.PaneItem)
local PaneTypes = require(script.Parent.PaneTypes)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useEasedProgress = require(script.Parent.useEasedProgress)
local usePaneVariants = require(script.Parent.usePaneVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local icon = BuilderIcons.Icon

local function PaneGroup(props)
	local tokens = useTokens()
	local group = props.group
	local hasText = group.text ~= nil
	local paneVariants = usePaneVariants(tokens, hasText)
	local isExpanded = props.isExpanded or not hasText

	local progress, v = useEasedProgress(if isExpanded then 1 else 0)
	local height, setHeight = React.useBinding(0)
	local scale, setScale = React.useBinding(1)

	local size_1000 = tokens.Size.Size_1000
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local y = guiObject.AbsoluteSize.Y
		if y > 0 then
			setScale(y / size_1000)
		end
	end, { size_1000 })

	local result = React.useMemo(function()
		return React.joinBindings({ height = height, progress = progress, scale = scale }):map(function(data): UDim2
			local scale = if data.scale > 0 then data.scale else 1
			return UDim2.new(1, 0, 0, data.height / scale * data.progress)
		end)
	end, { height, progress, scale })

	local rotation = React.useMemo(function()
		return progress:map(function(value: number)
			return value * -180
		end)
	end, { progress })

	local children = {}
	for layoutOrder, item in group.items do
		children[tostring(item.id)] = React.createElement(PaneItem, {
			depth = item.depth or (if hasText then 1 else 0),
			isActive = item.id == props.activeItemId,
			item = item,
			LayoutOrder = layoutOrder,
			onActivated = if item.onActivated ~= nil or props.hasPaneAction then props.onItemActivated else nil,
			testId = item.testId or `{props.railTestId}--pane-item-{item.id}`,
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = paneVariants.group.tag,
		testId = props.testId,
	}, {
		Header = if hasText
			then React.createElement(View, {
				LayoutOrder = 1,
				onActivated = function()
					props.onToggled(group.id, not props.isExpanded)
				end,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				tag = paneVariants.groupHeader.tag,
				testId = `{props.testId}--header`,
			}, {
				Text = React.createElement(Text, {
					LayoutOrder = 1,
					tag = paneVariants.groupHeaderText.tag,
					testId = `{props.testId}--text`,
					Text = group.text,
				}),
				Chevron = React.createElement(Icon, {
					LayoutOrder = 2,
					name = icon.ChevronLargeDown,
					Rotation = rotation,
					testId = `{props.testId}--chevron`,
				}),
			})
			else nil,

		Items = React.createElement(View, {
			LayoutOrder = 2,
			Size = if hasText then result else nil,
			tag = paneVariants.groupItems.tag,
			testId = `{props.testId}--items`,
			Visible = isExpanded or v,
		}, {
			Rows = React.createElement(View, {
				onAbsoluteSizeChanged = if hasText
					then function(guiObject)
						setHeight(guiObject.AbsoluteSize.Y)
					end
					else nil,

				tag = paneVariants.groupRows.tag,
				testId = `{props.testId}--rows`,
			}, children),
		}),
	})
end

return React.memo(PaneGroup)