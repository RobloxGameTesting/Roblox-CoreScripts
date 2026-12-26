local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Foundation = require(parent.Foundation)

local SplitPaneEducationalTourSteps = require(script.Parent.SplitPaneEducationalTourSteps)

local getSplitPaneEducationalTourVideoAssetId = require(script.Parent.getSplitPaneEducationalTourVideoAssetId)

local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

return function(data)
	local step = data.step
	if step == nil then
		return nil
	end
	local v
	if data.isCollapsedStepOne and not data.isDirectionalInput then
		v = { side = PopoverSide.Bottom, align = PopoverAlign.End }
	elseif data.isDirectionalInput and (data.stepIndex == 2 or data.stepIndex == 3) then
		v = {
			side = PopoverSide.Top,
			align = PopoverAlign.Center,
		}
	elseif data.stepIndex == 1 then
		v = { side = PopoverSide.Left, align = PopoverAlign.Center }
	elseif data.stepIndex == 2 then
		v = { side = PopoverSide.Top, align = PopoverAlign.Center }
	else
		v = { side = PopoverSide.Bottom, align = PopoverAlign.End }
	end
	local title
	if data.stepIndex == 1 then
		title = data.localized.stepOneTitle
	elseif data.stepIndex == 2 then
		title = data.localized.stepTwoTitle
	else
		title = data.localized.stepThreeTitle
	end
	local description
	if data.stepIndex == 1 then
		description = if data.isCollapsedStepOne
			then data.localized.stepOneCollapsedDescription
			else data.localized.stepOneExpandedDescription
	elseif data.stepIndex == 2 then
		description = data.localized.stepTwoDescription
	else
		description = data.localized.stepThreeDescription
	end
	return {
		stepIndex = data.stepIndex,
		totalSteps = data.totalSteps,
		isFinal = step.isFinal == true,
		primaryActionText = if step.isFinal then data.localized.finishTourButton else data.localized.continueButton,
		skipActionText = if step.isFinal then nil else data.localized.skipTourButton,
		title = title,
		text = description,
		side = v.side,
		align = v.align,
		videoAssetId = getSplitPaneEducationalTourVideoAssetId(step, data.isGamepadVideo, data.isCollapsedStepOne),
	}
end