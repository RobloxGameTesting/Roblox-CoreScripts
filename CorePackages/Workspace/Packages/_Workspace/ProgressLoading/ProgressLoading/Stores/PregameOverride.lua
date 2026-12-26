local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(nil)

local function setPregameOverride(p, setAt: number?)
	if p == nil then
		fn(nil)
		return
	end
	local clone = table.clone(p)
	clone.setAt = setAt or os.clock()
	fn(clone)
end

local function claims(p, placeId: number, p2: number): boolean
	return p.placeId == placeId and p2 - (p.setAt or 0) <= 15
end

return {
	getPregameOverride = signal,
	setPregameOverride = setPregameOverride,
	claims = claims,
}