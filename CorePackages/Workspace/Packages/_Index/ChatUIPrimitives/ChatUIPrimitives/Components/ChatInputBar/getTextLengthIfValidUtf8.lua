local function getTextLengthIfValidUtf8(value: string)
	if utf8.len(value) == nil then
		return nil
	end
	return utf8.len(utf8.nfcnormalize(value))
end

return getTextLengthIfValidUtf8