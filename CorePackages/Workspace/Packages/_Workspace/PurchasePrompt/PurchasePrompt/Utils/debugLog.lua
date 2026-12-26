local defineFastFlag = game:DefineFastFlag("PPDebugLogging", false)

return function(callback)
	if not defineFastFlag or not callback then
		return
	end
	print("[PurchasePrompt]" .. callback())
end