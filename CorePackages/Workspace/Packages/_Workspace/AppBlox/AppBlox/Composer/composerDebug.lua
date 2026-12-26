local isEnabled = false

local ComposerDebug = {}

function ComposerDebug.setEnabled(enabled: boolean)
	isEnabled = enabled
end

function ComposerDebug.isEnabled()
	return isEnabled
end

function ComposerDebug.log(p: string, p2: string?)
	if not isEnabled then
		return
	end
	if p2 then
		print(`[Composer] {p} | {p2}`)
	else
		print(`[Composer] {p}`)
	end
end

return ComposerDebug