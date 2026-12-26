local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local Cryo = require(parent.Cryo)

local function isEmoji(x: number): boolean
	return x >= 9728 and x <= 9983
		or x >= 9984 and x <= 10175
		or x >= 127744 and x <= 128511
		or x >= 128512 and x <= 128591
		or x >= 128640 and x <= 128767
		or x >= 128768 and x <= 128895
		or x >= 129280 and x <= 129535
		or x >= 127462 and x <= 127487
		or x >= 127344 and x <= 127569
		or x >= 129536 and x <= 129791
end

local function getStringHasEmoji(contactName: string): boolean -- 2 equivalent calls inferred from this helper
	for _, code in utf8.codes(contactName) do
		if isEmoji(code) then
			return true
		end
	end
	return false
end

local function uprankContactsWithEmoji(p)
	return Cryo.List.sort(p, function(a, b)
		if a.contactName and b.contactName then
			local stringHasEmoji = getStringHasEmoji(a.contactName) -- inferred equivalent call
			if stringHasEmoji ~= getStringHasEmoji(b.contactName) then -- inferred equivalent call
				return stringHasEmoji
			end
			if a.contactName ~= b.contactName then
				return string.upper(a.contactName) < string.upper(b.contactName)
			end
		end
		return (a.contactId or "") < (b.contactId or "")
	end)
end

return uprankContactsWithEmoji