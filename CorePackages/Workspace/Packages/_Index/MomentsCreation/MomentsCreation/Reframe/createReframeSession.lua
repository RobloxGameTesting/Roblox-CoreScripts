local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local createEditSession = require(MomentsCreation.Stores.createEditSession)
local reframeModes = require(MomentsCreation.Reframe.reframeModes)

local function createReframeSession()
	local editSession = createEditSession()
	local baseline
	return {
		getDraft = editSession.getDraft,
		getIsDirty = editSession.getIsDirty,
		begin = function(p)
			baseline = p
			editSession.begin(p)
		end,
		update = editSession.update,
		commit = function()
			local commit = editSession.commit()
			baseline = commit
			return commit
		end,
		discard = editSession.discard,
		getBaseline = function()
			return baseline
		end,
	}
end

return createReframeSession