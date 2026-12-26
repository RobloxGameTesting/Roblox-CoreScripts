return function(p: string, p2: string, p3: string, p4: string?, p5: number?)
	local texts = {}

	if p4 ~= nil then
		table.insert(texts, p .. p4 .. p2 .. p3)
	else
		table.insert(texts, p .. p2 .. p3)
	end

	if p5 ~= nil then
		local text = tostring(p5)
		if p4 ~= nil then
			table.insert(texts, p .. p4 .. p2 .. text .. p3)
		else
			table.insert(texts, p .. p2 .. text .. p3)
		end
	end

	return texts
end