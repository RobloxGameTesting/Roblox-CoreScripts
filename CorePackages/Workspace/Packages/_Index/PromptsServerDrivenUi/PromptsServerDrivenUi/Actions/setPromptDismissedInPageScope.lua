local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local getSduiClientPageScope = require(parent.SduiCoreSystem).getSduiClientPageScope

local function setPromptDismissedInPageScope(p: string, promptDismissedInPageScope: string)
	local sduiClientPageScope = getSduiClientPageScope(p)
	local dismissedPromptTypes = sduiClientPageScope.get("dismissedPromptTypes")
	local clone
	if typeof(dismissedPromptTypes) == "table" then
		clone = table.clone(dismissedPromptTypes)
	else
		clone = {}
	end
	clone[promptDismissedInPageScope] = true
	sduiClientPageScope.set("dismissedPromptTypes", clone)
end

return setPromptDismissedInPageScope