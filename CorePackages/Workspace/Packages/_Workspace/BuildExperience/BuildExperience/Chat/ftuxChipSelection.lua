local function trim(text: string) -- 6 equivalent calls inferred from this helper
	return string.match(text, "^%s*(.-)%s*$") or ""
end

local function create()
	local clone = {}
	local resolvedPrompt
	local typedText = false

	local function reset() -- 1 equivalent call inferred from this helper
		clone = {}
		resolvedPrompt = nil
		typedText = false
	end

	local function addChip(p: string, text: string?)
		if text ~= nil and trim(text) == "" then -- inferred equivalent call
			reset() -- inferred equivalent call
		end
		if table.find(clone, p) == nil then
			table.insert(clone, p)
		end
	end

	local function setResolvedPrompt(p: string, text: string?)
		if text ~= nil and trim(text) ~= "" then -- inferred equivalent call
			typedText = typedText or resolvedPrompt == nil or trim(text) ~= trim(resolvedPrompt) -- inferred equivalent call
		end
		resolvedPrompt = p
	end

	local function snapshot(text: string)
		if #clone == 0 then
			return nil
		end
		local resolvedPrompt2 = resolvedPrompt
		return {
			chips = table.clone(clone),
			typedText = typedText or resolvedPrompt2 == nil or trim(text) ~= trim(resolvedPrompt2), -- inferred equivalent call
			resolvedPrompt = resolvedPrompt2,
		}
	end

	local function getResolvedPrompt()
		return resolvedPrompt
	end

	local function restore(data)
		clone = table.clone(data.chips)
		resolvedPrompt = data.resolvedPrompt
		typedText = data.typedText
	end

	return {
		getResolvedPrompt = getResolvedPrompt,
		reset = reset,
		addChip = addChip,
		setResolvedPrompt = setResolvedPrompt,
		snapshot = snapshot,
		restore = restore,
	}
end

return { create = create }