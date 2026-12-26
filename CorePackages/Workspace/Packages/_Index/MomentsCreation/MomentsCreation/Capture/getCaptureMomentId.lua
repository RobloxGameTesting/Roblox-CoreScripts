local function getCaptureMomentId(p): string?
	if typeof(p) ~= "table" then
		return nil
	end
	if p.assetId ~= nil then
		return `creation:{p.assetId}`
	end
	if p.LocalId ~= nil then
		return `creation:{p.LocalId}`
	end
	return nil
end

return getCaptureMomentId