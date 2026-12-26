local function forwardErrorToScriptContext(p, value: string?)
	task.spawn(function()
		local v = value or ""
		error(tostring(p) .. "\n" .. v, 0)
	end)
end

return forwardErrorToScriptContext