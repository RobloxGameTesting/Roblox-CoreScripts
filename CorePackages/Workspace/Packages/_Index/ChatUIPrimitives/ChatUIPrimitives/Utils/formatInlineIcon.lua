local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)

local function formatInlineIcon(p: string, items): string
	local keys = { "family" }
	local dict = { family = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json" }

	if items ~= nil then
		for key, item in items do
			if key ~= "family" then
				if dict[key] == nil then
					table.insert(keys, key)
				end
				dict[key] = item
			end
		end
	end

	table.sort(keys)

	local texts = table.create(#keys)
	for k, key in keys do
		texts[k] = `{escapeRichText(key)}='{escapeRichText(dict[key])}'`
	end

	return `<font {table.concat(texts, " ")}>{escapeRichText(p)}</font>`
end

return formatInlineIcon