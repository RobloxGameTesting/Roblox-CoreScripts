local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Rodux = require(parent.Rodux)
local Dictionary = require(parent.llama).Dictionary
local ExpChatShared = require(parent.ExpChatShared)

local Actions = ExpChat.Actions
local AdorneeAdded = require(Actions.AdorneeAdded)
local PlayerRemoved = ExpChatShared.Actions.PlayerRemoved
local HumanoidDied = require(Actions.HumanoidDied)

local function findFirstChildByNameAndClass(instance, name: string, className: string)
	for _, child in ipairs(instance:GetChildren()) do
		if child.Name == name and child:IsA(className) then
			return child
		end
	end

	return nil
end

return Rodux.createReducer({}, {
	[AdorneeAdded.name] = function(p, data)
		local firstChild = findFirstChildByNameAndClass(data.character, "Head", "BasePart")
		local v = if data.humanoid.Health == 0 then firstChild else data.character

		return Dictionary.join(p, { [data.userId] = v })
	end,

	[HumanoidDied.name] = function(instances, p)
		local instance = instances[p.userId]
		local firstChild
		if instance then
			firstChild = findFirstChildByNameAndClass(instance, "Head", "BasePart") or instance
		end

		return Dictionary.join(instances, { [p.userId] = firstChild })
	end,

	[PlayerRemoved.name] = function(p, p2)
		return Dictionary.removeKey(p, p2.userId)
	end,
})