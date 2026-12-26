local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)

local function useTranscribedSamples()
	local binding, setBinding = React.useBinding({})
	local ref = React.useRef(nil)

	local function begin(p: number)
		ref.current = ref.current or p
	end

	local function commit(endIdx: number)
		local current = ref.current
		ref.current = nil
		if current == nil or current > endIdx then
			return
		end
		local clone = table.clone(binding:getValue())
		table.insert(clone, { startIdx = current, endIdx = endIdx })
		setBinding(clone)
	end

	local function reset()
		ref.current = nil
		setBinding({})
	end

	return {
		binding = binding,
		begin = begin,
		commit = commit,
		reset = reset,
	}
end

return useTranscribedSamples