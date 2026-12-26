local bodyParts = table.freeze({
	Enum.BodyPart.Head,
	Enum.BodyPart.Torso,
	Enum.BodyPart.LeftArm,
	Enum.BodyPart.RightArm,
	Enum.BodyPart.LeftLeg,
	Enum.BodyPart.RightLeg,
})

local function getColor(data, bodyPart)
	if bodyPart == Enum.BodyPart.Head then
		return data.HeadColor
	elseif bodyPart == Enum.BodyPart.Torso then
		return data.TorsoColor
	elseif bodyPart == Enum.BodyPart.LeftArm then
		return data.LeftArmColor
	elseif bodyPart == Enum.BodyPart.RightArm then
		return data.RightArmColor
	elseif bodyPart == Enum.BodyPart.LeftLeg then
		return data.LeftLegColor
	end
	return data.RightLegColor
end

local function setColor(state, bodyPart, color: Color3): boolean
	if getColor(state, bodyPart) == color then
		return false
	end
	if bodyPart == Enum.BodyPart.Head then
		state.HeadColor = color
	elseif bodyPart == Enum.BodyPart.Torso then
		state.TorsoColor = color
	elseif bodyPart == Enum.BodyPart.LeftArm then
		state.LeftArmColor = color
	elseif bodyPart == Enum.BodyPart.RightArm then
		state.RightArmColor = color
	elseif bodyPart == Enum.BodyPart.LeftLeg then
		state.LeftLegColor = color
	else
		state.RightLegColor = color
	end
	return true
end

local function getColors(data)
	local colors = table.create(#bodyParts)
	for _, bodyPart in bodyParts do
		table.insert(colors, getColor(data, bodyPart))
	end
	return colors
end

return {
	BODY_PARTS = bodyParts,
	getColor = getColor,
	getColors = getColors,
	setColor = setColor,
}