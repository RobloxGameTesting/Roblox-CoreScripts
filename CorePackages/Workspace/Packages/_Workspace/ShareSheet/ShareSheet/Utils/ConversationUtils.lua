local function getDisplayName(p)
	local titleForViewer = p.titleForViewer
	return if titleForViewer and titleForViewer ~= "" then titleForViewer else p.title or ""
end

return { getDisplayName = getDisplayName }