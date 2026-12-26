local function substituteAmount(text: string, p: string)
	local text2 = string.gsub(text, "{amount}", tostring(p))
	return text2
end

local function substituteReceiverNotAllowed(text: string, p: string)
	local replacement = tostring(p)
	local text2 = string.gsub(text, "{userName}", replacement)
	local text3 = string.gsub(text2, "{username}", replacement)
	return text3
end

local function substituteUsername(text: string, p: string)
	local text2 = string.gsub(text, "{username}", tostring(p))
	return text2
end

local function substituteMinAmount(text: string, p: string)
	local text2 = string.gsub(text, "{minAmount}", tostring(p))
	return text2
end

local function substituteMaxAmount(text: string, p: string)
	local text2 = string.gsub(text, "{maxAmount}", tostring(p))
	return text2
end

return {
	substituteAmount = substituteAmount,
	substituteReceiverNotAllowed = substituteReceiverNotAllowed,
	substituteUsername = substituteUsername,
	substituteMinAmount = substituteMinAmount,
	substituteMaxAmount = substituteMaxAmount,
}