local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent

local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local signal, setAppFoundationThemeName = Signals.createSignal(nil)

return {
	getAppFoundationThemeName = signal,
	setAppFoundationThemeName = setAppFoundationThemeName,
}