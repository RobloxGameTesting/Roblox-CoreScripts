local LocalizationService = game:GetService("LocalizationService")
local Chat = game:GetService("Chat")

local dict = {
	System = "InGame.Chat.Label.SystemMessagePrefix",
	Team = "InGame.Chat.Label.TeamMessagePrefix",
}

local v = {
	["From(%s.+)"] = {
		English = "From",
		LocalizationKey = "InGame.Chat.Label.From",
	},

	["To(%s.+)"] = {
		English = "To",
		LocalizationKey = "InGame.Chat.Label.To",
	},
}

local ChatLocalization = { _hasFetchedLocalization = false }

function ChatLocalization:_getTranslator()
	if not self._translator and not self._hasFetchedLocalization then
		self._hasFetchedLocalization = true

		local chatLocalization = Chat:WaitForChild("ChatLocalization", 4)
		if chatLocalization then
			self._translator = chatLocalization:GetTranslator(LocalizationService.RobloxLocaleId)
			LocalizationService:GetPropertyChangedSignal("RobloxLocaleId"):Connect(function()
				self._hasFetchedLocalization = false
				self._translator = nil
			end)
		else
			warn("Missing ChatLocalization. Chat interface will not be localized.")
		end
	end
	return self._translator
end

function ChatLocalization:Get(err, p, p2)
	local v = p
	pcall(function()
		local translator = self:_getTranslator()
		if translator then
			v = translator:FormatByKey(err, p2)
		else
			warn("Missing Translator. Used default for", err)
		end
	end)
	return v
end

function ChatLocalization:LocalizeFormattedMessage(text)
	local start, finish = string.find(text, "{RBX_LOCALIZATION_KEY}")
	if not start then
		return text
	end

	local start2, finish2 = string.find(text, "{RBX_LOCALIZATION_DEFAULT}")
	if not start2 then
		return text
	end

	local start3, finish3 = string.find(text, "{RBX_LOCALIZATION_PARAMS}")
	local text2 = string.sub(text, finish + 1, start2 - 1)

	if not start3 then
		local text3 = string.sub(text, finish2 + 1)
		return self:Get(text2, text3)
	end

	local text3 = string.sub(text, finish2 + 1, start3 - 1)
	local text4 = string.sub(text, finish3 + 1)
	local dict = {}
	for match, v in string.gmatch(text4, "([^%s]+)=([^%s]+)") do
		dict[match] = v
	end

	return self:Get(text2, text3, dict)
end

function ChatLocalization:FormatMessageToSend(p, p2, p3, p4)
	if p3 and p4 then
		return "{RBX_LOCALIZATION_KEY}" .. p .. "{RBX_LOCALIZATION_DEFAULT}" .. p2 .. "{RBX_LOCALIZATION_PARAMS}"
			.. p3 .. "=" .. p4
	end
	return "{RBX_LOCALIZATION_KEY}" .. p .. "{RBX_LOCALIZATION_DEFAULT}" .. p2
end

function ChatLocalization:tryLocalize(text)
	if dict[text] then
		return self:Get(dict[text], text)
	end

	for pattern, v2 in pairs(dict) do
		if string.find(text, pattern) then
			local replacement = self:Get(v2, pattern)
			return string.gsub(text, pattern, replacement, 1)
		end
	end

	for pattern, v2 in pairs(v) do
		local start = string.find(text, pattern)
		local result = string.match(text, pattern)
		if start and result then
			local result2 = self:Get(v2.LocalizationKey, v2.English)
			local text2 = if start > 1 then text:sub(1, start - 1) else ""
			return text2 .. result2 .. result
		end
	end

	return text
end

return ChatLocalization