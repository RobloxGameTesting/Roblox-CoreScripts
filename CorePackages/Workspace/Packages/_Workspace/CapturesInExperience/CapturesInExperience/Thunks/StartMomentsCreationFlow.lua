local Package = script.Parent.Parent
local parent = Package.Parent

local MomentsCreationFlowOpened = require(Package.Actions.MomentsCreationFlowOpened)
local Types = require(Package.Types)
local FFlagCapturesInExpUseMomentsCreation = require(Package.Flags.FFlagCapturesInExpUseMomentsCreation)
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)

if FFlagCapturesInExpUseMomentsCreation then
	return function(p, p2: string, p3: string?)
		return function(object)
			local Constants = require(Package.Constants)
			if object:getState()[Constants.RoduxKey].MomentsCreationFlow.IsOpen then
				return
			end

			local MomentsCreation = require(parent.MomentsCreation)
			local creationFlowState = MomentsCreation.Enums.CreationFlowState
			local getCreationFlowStore = MomentsCreation.Stores.GetCreationFlowStore
			local creationFlowStore = getCreationFlowStore(false)

			MomentsCreation.resetCreationFlow(creationFlowState.Preview)
			creationFlowStore.onSelectedCaptureUpdated(p)
			MomentsCreation.beginCreationFlow(
				if FFlagCapturesCarouselMomentsButton and p3 then p3 else "Captures"
			)
			object:dispatch(MomentsCreationFlowOpened(p, p2))
		end
	end
end

local MomentsCreationFlow = require(parent.MomentsCreationFlow)
local CreationFlowState = MomentsCreationFlow.Enums.CreationFlowState
local SelectedCaptureUpdated = MomentsCreationFlow.Actions.SelectedCaptureUpdated
local CreationFlowStateUpdated = MomentsCreationFlow.Actions.CreationFlowStateUpdated

return function(p, p2: string, _: string?)
	return function(object)
		object:dispatch(MomentsCreationFlowOpened(p, p2))
		object:dispatch(CreationFlowStateUpdated(CreationFlowState.Preview))
		object:dispatch(SelectedCaptureUpdated(p))
	end
end