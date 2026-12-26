local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent

local SoundManager = require(parent.SoundManager)
local soundManager = SoundManager.SoundManager
local Sounds = SoundManager.Sounds
local SoundGroups = SoundManager.SoundGroups

local InteractionFeedbackContext = require(script.Parent.InteractionFeedbackContext)
local triggerHaptic = require(script.Parent.triggerHaptic)

soundManager.init()

local function triggerFeedback(key: string, key2, dict, vector3: Vector3, p: number, p2: string?, p3)
	if not dict then
		error("No config table was provided to InteractionFeedbackManager. Something is wrong.")
	end

	local entry = dict[key]
	if not entry then
		return
	end

	local entry2 = entry[key2]
	if not entry2 then
		return
	end

	local sound = entry2.Sound
	if sound then
		local sound2 = Sounds[sound]
		if not sound2 then
			error(
				"Sound " .. sound .. " not found in SoundManager given contextKey: " .. key
					.. " and interactionType: " .. tostring(key2) .. ". Please check the Sounds.lua file."
			)
		end
		soundManager:PlaySound(sound2.Name, {}, SoundGroups.AppBackground)
	end

	local haptic = entry2.Haptic
	if haptic then
		triggerHaptic(
			haptic,
			vector3,
			p,
			key,
			key2,
			p2,
			p3
		)
	end
end

return triggerFeedback