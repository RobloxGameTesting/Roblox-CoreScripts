local MockTranslator = {}

function MockTranslator:FormatByKey(p, _): string
	return tostring(p)
end

return MockTranslator