local HttpService = game:GetService("HttpService")

local defineFastString = game:DefineFastString("MrRouterEnvName", "")

local MrRouterHeaders = {}

function MrRouterHeaders.generateTraceparent(): string
	local text = HttpService:GenerateGUID(false):gsub("-", ""):lower()
	local text2 = HttpService:GenerateGUID(false):gsub("-", ""):sub(1, 16):lower()
	return string.format("00-%s-%s-01", text, text2)
end

function MrRouterHeaders.mergeMrRouterInTracestate(tracestate: string?, defineFastString: string): string
	local text = "mrrouter-env=" .. defineFastString

	local texts = {}
	if tracestate and #tracestate > 0 then
		for text2 in tracestate:gmatch(" *([^,]+)") do
			table.insert(texts, text2)
		end
	end

	local function isMrRouterEntry(text: string): boolean -- 2 equivalent calls inferred from this helper
		return text:sub(1, 13) == "mrrouter-env="
	end

	local index
	for i, text2 in ipairs(texts) do
		if isMrRouterEntry(text2) then -- inferred equivalent call
			index = i
			break
		end
	end

	if index == nil then
		table.insert(texts, text)
		return table.concat(texts, ",")
	end

	local texts2 = {}
	for _, text2 in ipairs(texts) do
		if not isMrRouterEntry(text2) then -- inferred equivalent call
			table.insert(texts2, text2)
		end
	end
	table.insert(texts2, index, text)
	return table.concat(texts2, ",")
end

function MrRouterHeaders.injectMrRouterHeaders(p)
	if #defineFastString == 0 then
		return p
	end

	local clone = if p then table.clone(p) else {}
	if not clone.Traceparent then
		clone.Traceparent = MrRouterHeaders.generateTraceparent()
	end
	clone.Tracestate = MrRouterHeaders.mergeMrRouterInTracestate(clone.Tracestate, defineFastString)
	return clone
end

MrRouterHeaders["jest.config"] = script["jest.config"]

return MrRouterHeaders