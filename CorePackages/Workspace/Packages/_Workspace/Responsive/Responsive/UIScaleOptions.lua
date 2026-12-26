local UIScaleOptions = {}

function UIScaleOptions.get(object)
	local success, result = pcall(function()
		return object:GetUIScaleOptions()
	end)
	return if success then result else nil
end

function UIScaleOptions.optionId(a: number, b: number): string
	return `{a}:{b}`
end

function UIScaleOptions.valueFromOption(text: string, value): number?
	local match, match2 = string.match(text, "^(%d+):(%d+)$")
	local key = tonumber(match)
	local number = tonumber(match2)
	if key and value.enabled[key] and value.values[key] == number then
		return number
	end
	return nil
end

function UIScaleOptions.equal(p, data): boolean
	if
		p.savedHundredths ~= data.savedHundredths
		or p.autoHundredths ~= data.autoHundredths
		or p.selectedIndex ~= data.selectedIndex
		or p.defaultIndex ~= data.defaultIndex
		or #p.values ~= #data.values
	then
		return false
	end
	for k, value in p.values do
		if value ~= data.values[k] or p.enabled[k] ~= data.enabled[k] then
			return false
		end
	end
	return true
end

function UIScaleOptions.valueForMode(data, flag: boolean)
	if flag == (data.savedHundredths ~= 0) then
		return nil
	end
	if not flag then
		return 0
	end
	local value = data.values[data.defaultIndex]
	return if value and value > 0 then value else nil
end

function UIScaleOptions.valueFromSlider(selectedIndex: number, p: number, p2, data)
	if
		data.savedHundredths == 0
		or selectedIndex ~= p
		or not data.enabled[selectedIndex]
		or not UIScaleOptions.equal(p2, data)
		or selectedIndex == data.selectedIndex
	then
		return nil
	end
	return data.values[selectedIndex]
end

return UIScaleOptions