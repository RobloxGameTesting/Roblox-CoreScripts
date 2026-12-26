local dict = { ["Feature.CustomForms.Label.Percent"] = "{number}%" }

local Testlocalization = {}

function Testlocalization.Format(_, key: string, dict2)
	return (string.gsub(dict[key] or key, "{(%w+)}", function(key: string)
		return if dict2 and dict2[key] ~= nil then tostring(dict2[key]) else "{" .. key .. "}"
	end))
end

function Testlocalization.GetLocale(): string
	return "en-us"
end

return Testlocalization