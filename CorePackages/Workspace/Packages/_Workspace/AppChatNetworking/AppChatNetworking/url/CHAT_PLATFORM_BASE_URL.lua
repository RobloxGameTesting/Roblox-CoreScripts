local AppChatNetworking = script:FindFirstAncestor("AppChatNetworking")
local parent = AppChatNetworking.Parent
local Url = require(parent.Http).Url

return `https://apis.{Url.DOMAIN}platform-chat-api`