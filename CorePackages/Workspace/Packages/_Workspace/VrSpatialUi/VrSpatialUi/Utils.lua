local function rescaleCFramePosition(cframe: CFrame, p: number): CFrame
	return cframe.Rotation + cframe.Position * p
end

return { rescaleCFramePosition = rescaleCFramePosition }