local ExpChat = script:FindFirstAncestor("ExpChat")
local Config = require(ExpChat.Config)

return function(p, data, p2)
	data = data or Config.ChatWindowFont
	p2 = p2 or Config.ChatWindowTextSize

	local text = p
	text = string.gsub(text, "transparency=[\"']%d%.?%d*[\"']", "transparency='1.0'")

	text = string.format(
		"<font transparency='1.0' family='%s' weight='%s' size='%s'><stroke transparency='1.0'>%s</stroke></font>",
		data.Family,
		string.gsub(tostring(data.Weight), "Enum.FontWeight.", ""),
		p2,
		text
	)

	if data.Style == Enum.FontStyle.Italic then
		text = "<i>" .. text .. "</i>"
	end

	return text
end