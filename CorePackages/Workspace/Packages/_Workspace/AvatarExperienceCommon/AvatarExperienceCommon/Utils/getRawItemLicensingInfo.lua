return function(p)
	if type(p) ~= "table" then
		return nil
	end
	return if p.itemLicensingInfo ~= nil then p.itemLicensingInfo else p.license
end