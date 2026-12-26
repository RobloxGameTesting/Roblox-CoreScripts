return function(items, languageCode: string?)
	if items == nil or languageCode == nil then
		return nil
	end

	for _, item in pairs(items) do
		local locale = item.locale
		if locale and locale.language and locale.language.languageCode == languageCode then
			return locale.language.name
		end
	end

	return nil
end