local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local CreationControllerContext = require(MomentsCreation.CreationController.CreationControllerContext)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function useCreationController()
	local creationController = React.useContext(CreationControllerContext)
	assert(creationController ~= nil, "useCreationController must be used within a CreationControllerProvider")
	return creationController
end

return useCreationController