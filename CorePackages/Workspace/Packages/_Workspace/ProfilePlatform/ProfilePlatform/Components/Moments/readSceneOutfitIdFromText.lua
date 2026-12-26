local function readSceneOutfitIdFromText(text: string): number?
	local result = string.match(text, 'name="Name">outfitId</string><int64 name="Value">(%d+)</int64>')
	local number = tonumber(result)
	if type(number) ~= "number" or number <= 0 or number % 1 ~= 0 then
		return nil
	end
	return number
end

return readSceneOutfitIdFromText