local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Types = require(Foundation.Components.Types)

local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local indexBindable = require(Foundation.Utility.indexBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local function withGuiObjectProps(props, state)
	if type(state) == "table" then
		state.AutoLocalize = props.AutoLocalize
		state.AutomaticSize = props.AutomaticSize
		if props.backgroundStyle then
			state.BackgroundColor3 = indexBindable(props.backgroundStyle, "Color3")
		else
			state.BackgroundColor3 = nil
		end

		if props.backgroundStyle then
			state.BackgroundTransparency = indexBindable(props.backgroundStyle, "Transparency")
		else
			state.BackgroundTransparency = nil
		end

		state.BorderSizePixel = props.BorderSizePixel
		state.BorderColor3 = props.BorderColor3
		state.BorderMode = props.BorderMode
		state.ClipsDescendants = props.ClipsDescendants
		state.Rotation = props.Rotation
		state.SizeConstraint = props.SizeConstraint

		if props.selection then
			state.Selectable = props.selection.Selectable
			state.SelectionImageObject = props.selection.SelectionImageObject
			state.SelectionOrder = props.selection.SelectionOrder
			state.NextSelectionDown = props.selection.NextSelectionDown
			state.NextSelectionLeft = props.selection.NextSelectionLeft
			state.NextSelectionRight = props.selection.NextSelectionRight
			state.NextSelectionUp = props.selection.NextSelectionUp
		end

		if props.selectionGroup ~= nil then
			if type(props.selectionGroup) == "boolean" or ReactIs.isBinding(props.selectionGroup) then
				state.SelectionGroup = props.selectionGroup
			else
				local selectionGroup = props.selectionGroup
				state.SelectionGroup = true
				state.SelectionBehaviorUp = selectionGroup.SelectionBehaviorUp
				state.SelectionBehaviorDown = selectionGroup.SelectionBehaviorDown
				state.SelectionBehaviorLeft = selectionGroup.SelectionBehaviorLeft
				state.SelectionBehaviorRight = selectionGroup.SelectionBehaviorRight
			end
		end

		state.Size = props.Size
	end
	local result = withCommonProps(props, state)

	result[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged
	result.onAbsoluteSizeChanged = nil
	result[React.Change.AbsolutePosition] = props.onAbsolutePositionChanged
	result.onAbsolutePositionChanged = nil

	local testIdTag = getTestIdTag(result.testId)

	if result[React.Tag] and testIdTag then
		result[React.Tag] ..= " " .. testIdTag
	else
		result[React.Tag] = result[React.Tag] or testIdTag
	end
	result.testId = nil

	return result
end

return withGuiObjectProps