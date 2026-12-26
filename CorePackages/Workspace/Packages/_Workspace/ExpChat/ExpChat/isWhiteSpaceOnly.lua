local textLabel = Instance.new("TextLabel")
textLabel.RichText = true
local function getContentText(text) -- 1 equivalent call inferred from this helper
	textLabel.Text = text
	return textLabel.ContentText
end

local function isWhitespaceOnly(text): boolean
	local contentText = getContentText(text) -- inferred equivalent call
	return string.find(contentText, "%S") == nil
end

return isWhitespaceOnly