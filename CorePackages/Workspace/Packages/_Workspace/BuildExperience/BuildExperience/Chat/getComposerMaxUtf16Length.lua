local function getComposerMaxUtf16Length(): number
	return if game:GetService("UserInputService"):GetPlatform() == Enum.Platform.Android then 5000 else math.huge
end

return getComposerMaxUtf16Length