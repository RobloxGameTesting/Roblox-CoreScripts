local messages = {
	imageInReview = "The generated image is still under review.",
	imagePreparing = "The generated image is still being prepared.",
	imageTooLarge = "The generated image exceeds the 5 MB limit.",
	imageTimedOut = "The generated image could not be downloaded in time.",
	imageFailed = "The generated image could not be downloaded.",
	moderated = "Roblox moderation altered this product's text.",
	noUniverse = "No universe is associated with this session.",
}

local function classify(text: string?)
	if text == nil then
		return nil
	end
	for k, pattern in messages do
		if string.find(text, pattern, 1, true) ~= nil then
			return k
		end
	end
	return nil
end

return {
	MESSAGES = messages,
	classify = classify,
}