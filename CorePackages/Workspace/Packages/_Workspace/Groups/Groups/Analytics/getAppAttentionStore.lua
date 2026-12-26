local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local AppAttention = require(parent.AppAttention)

local appAttentionStore

local function getAppAttentionStore()
	if appAttentionStore == nil then
		appAttentionStore = AppAttention.createAppAttentionStore()
	end
	return appAttentionStore
end

return getAppAttentionStore