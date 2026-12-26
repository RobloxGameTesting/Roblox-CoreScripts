local HttpService = game:GetService("HttpService")

local types = require(script.Parent.Parent.Stores.types)

local FFlagDebugTimeToInteractiveTracker = require(script.Parent.FFlagDebugTimeToInteractiveTracker)

local function formatPayload(value) -- 1 equivalent call inferred from this helper
	if value == nil then
		return ""
	end

	if type(value) ~= "table" then
		return tostring(value)
	end

	local success, result = pcall(function()
		return HttpService:JSONEncode(value)
	end)
	if success then
		return result
	end

	return tostring(value)
end

local function formatMilestones(list): string
	if not list or #list == 0 then
		return ""
	end

	local texts = {}
	for _, item in list do
		local text = ""

		if item.totalMemoryMB or item.luaHeapMB then
			text = (" [mem: total=%.1fMB lua=%.1fMB]"):format(item.totalMemoryMB or 0, item.luaHeapMB or 0)
		end
		table.insert(texts, ("  %s %.0fms%s"):format(item.name, item.deltaMs, text))

		if item.subphases then
			for _, subphase in item.subphases do
				table.insert(texts, ("    -> %s %.0fms"):format(subphase.name, subphase.deltaMs or 0))
			end
		end
		if item.requests then
			for _, request in item.requests do
				table.insert(texts, ("    -> [req] %s %.0fms"):format(request.name, request.deltaMs or 0))
			end
		end
	end

	return "\n" .. table.concat(texts, "\n")
end

return function(p: string, p2: string, p3: number?, value, list)
	if not FFlagDebugTimeToInteractiveTracker then
		return
	end

	local text = ("[TimeToInteractiveTracker][%s]"):format(p)
	local formattedPayload = formatPayload(value) -- inferred equivalent call

	local list2 = { text, p2 }
	if p3 ~= nil then
		table.insert(list2, ("%.0fms"):format(p3))
	end
	if formattedPayload ~= "" then
		table.insert(list2, formattedPayload)
	end

	local formattedMilestones = formatMilestones(list)
	if formattedMilestones ~= "" then
		table.insert(list2, formattedMilestones)
	end

	print(table.unpack(list2))
end