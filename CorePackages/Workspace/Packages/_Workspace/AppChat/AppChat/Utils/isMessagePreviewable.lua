local function isMessagePreviewable(p)
	if p.isPreviewable ~= nil then
		return p.isPreviewable
	end
	if p.is_previewable ~= nil then
		return p.is_previewable
	end
	return false
end

return isMessagePreviewable