local HttpService = game:GetService("HttpService")

local chatTypes = require(script.Parent.chatTypes)

local function create(text: string)
	return {
		type = "resource",
		resource = {
			uri = "pasted-text:" .. HttpService:GenerateGUID(false),
			text = text,
			mimeType = "text/plain",
		},
	}
end

local function getPastedText(item) -- 1 equivalent call inferred from this helper
	if item.type == "resource" and string.sub(item.resource.uri, 1, 12) == "pasted-text:" then
		return item.resource.text
	end
	return nil
end

local function getId(p): string?
	if p.type == "resource" and string.sub(p.resource.uri, 1, 12) == "pasted-text:" then
		return string.sub(p.resource.uri, 13)
	end
	return nil
end

local function hasPastedText(items): boolean
	for _, item in items do
		if getPastedText(item) ~= nil then -- inferred equivalent call
			return true
		end
	end
	return false
end

return {
	create = create,
	getPastedText = getPastedText,
	getId = getId,
	hasPastedText = hasPastedText,
}