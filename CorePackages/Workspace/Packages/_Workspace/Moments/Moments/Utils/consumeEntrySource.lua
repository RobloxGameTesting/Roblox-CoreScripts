local function consumeEntrySource(p, dict)
	if not p or not p.getParam then
		return "watch_tab"
	end

	local param = p.getParam("extraProps")
	if type(param) == "table" and type(param.source) == "string" then
		local text = `extraProps:{tostring(param)}:{param.source}`
		if not dict[text] then
			dict[text] = true
			return param.source
		end
	end

	local param2 = p.getParam("source")
	if type(param2) == "string" then
		local state = p.state
		local v = if type(state) == "table" and state.params ~= nil then state.params else state
		local text = `params:{tostring(v)}:{param2}`
		if not dict[text] then
			dict[text] = true
			return param2
		end
	end

	return "watch_tab"
end

return consumeEntrySource