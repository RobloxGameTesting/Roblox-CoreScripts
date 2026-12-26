local JoinExperienceAction = require(script.Parent.JoinExperienceAction)
local PlayExperienceAction = require(script.Parent.PlayExperienceAction)
local ChatAction = require(script.Parent.ChatAction)
local ViewProfileAction = require(script.Parent.ViewProfileAction)
local UnlockExperienceAction = require(script.Parent.UnlockExperienceAction)

local Types = require(script.Parent.Types)

local ActionFactories = {}

local actionFactories = {
	JoinExperienceAction,
	PlayExperienceAction,
	ChatAction,
	ViewProfileAction,
	UnlockExperienceAction,
}

for _, actionFactory in actionFactories do
	for k, actionFactory2 in actionFactory do
		assert(ActionFactories[k] == nil, "Duplicate GameJoinCard action key: " .. tostring(k))
		ActionFactories[k] = actionFactory2
	end
end

return ActionFactories