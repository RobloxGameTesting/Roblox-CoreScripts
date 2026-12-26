local Types = require(script.Parent.Types)

local function isValidMessage(message): boolean
	return Types.isValidMessage(message) == true
end

local function isValidMessageDraft(p): boolean
	return Types.isValidMessageDraft(p) == true
end

return {
	isValidMessage = isValidMessage,
	isValidMessageDraft = isValidMessageDraft,
}