local function formatCaughtError(err, p)
	local text = `[CoreScriptsErrorBoundary surface={p.surface}]`
	if p.componentStack then
		text ..= p.componentStack
	end

	if typeof(err) == "table" and err.message ~= nil and err.stack ~= nil then
		return text .. "\n------ Error caught by React ------\n" .. tostring(err.message)
			.. "\n------ Error caught by React ------\n" .. tostring(err.stack)
	end

	return tostring(err) .. "\n" .. text
end

return formatCaughtError