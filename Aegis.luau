local Players = game:GetService("Players")
local Http = game:GetService("HttpService")

local Clipboard = setclipboard or toclipboard or set_clipboard

--------------------------------------------------
-- CLEAN
--------------------------------------------------

pcall(function()
	if game.CoreGui:FindFirstChild("AEGIS") then
		game.CoreGui.AEGIS:Destroy()
	end
end)

--------------------------------------------------
-- GUI
--------------------------------------------------

local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "AEGIS"
gui.IgnoreGuiInset = true

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0,550,0,350)
main.Position = UDim2.new(0.5,-275,0.5,-175)
main.BackgroundColor3 = Color3.fromRGB(18,18,18)
main.Active = true
main.Draggable = true

local scroll = Instance.new("ScrollingFrame", main)
scroll.Size = UDim2.new(1,-20,1,-70)
scroll.Position = UDim2.new(0,10,0,10)
scroll.BackgroundColor3 = Color3.fromRGB(25,25,25)

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0,6)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scroll.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y)
	scroll.CanvasPosition = Vector2.new(0,layout.AbsoluteContentSize.Y)
end)

local box = Instance.new("TextBox", main)
box.Size = UDim2.new(0.75,0,0,40)
box.Position = UDim2.new(0.02,0,1,-45)
box.PlaceholderText = "Message | /image | /img | /fetch"

local send = Instance.new("TextButton", main)
send.Size = UDim2.new(0.2,0,0,40)
send.Position = UDim2.new(0.78,0,1,-45)
send.Text = "Send"

--------------------------------------------------
-- BUBBLES
--------------------------------------------------

local function textBubble(text)
	local b = Instance.new("TextLabel", scroll)
	b.Size = UDim2.new(1,-10,0,0)
	b.AutomaticSize = Enum.AutomaticSize.Y
	b.TextWrapped = true
	b.BackgroundColor3 = Color3.fromRGB(35,35,35)
	b.TextColor3 = Color3.new(1,1,1)
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Text = text
end

local function linkBubble(url)
	local frame = Instance.new("Frame", scroll)
	frame.Size = UDim2.new(1,-10,0,50)
	frame.BackgroundColor3 = Color3.fromRGB(35,35,35)

	local txt = Instance.new("TextLabel", frame)
	txt.Size = UDim2.new(1,-80,1,0)
	txt.Text = url
	txt.TextWrapped = true
	txt.BackgroundTransparency = 1
	txt.TextColor3 = Color3.new(1,1,1)

	local copy = Instance.new("TextButton", frame)
	copy.Size = UDim2.new(0,70,1,0)
	copy.Position = UDim2.new(1,-70,0,0)
	copy.Text = "Copy"

	copy.MouseButton1Click:Connect(function()
		if Clipboard then Clipboard(url) end
	end)
end

--------------------------------------------------
-- IMAGE DETECT
--------------------------------------------------

local function isImage(url)
	url = url:lower()
	return url:find(".png") or url:find(".jpg") or url:find(".jpeg")
		or url:find(".webp") or url:find(".gif")
end

--------------------------------------------------
-- IMAGE VIEW
--------------------------------------------------

local function imageBubble(url)
	local frame = Instance.new("Frame", scroll)
	frame.Size = UDim2.new(1,-10,0,220)
	frame.BackgroundColor3 = Color3.fromRGB(35,35,35)

	local img = Instance.new("ImageLabel", frame)
	img.Size = UDim2.new(1,-10,1,-30)
	img.Position = UDim2.new(0,5,0,5)
	img.BackgroundTransparency = 1
	img.ScaleType = Enum.ScaleType.Fit
	img.Image = url

	local status = Instance.new("TextLabel", frame)
	status.Size = UDim2.new(1,0,0,25)
	status.Position = UDim2.new(0,0,1,-25)
	status.BackgroundTransparency = 1
	status.TextColor3 = Color3.fromRGB(200,200,200)
	status.Text = "Loading..."

	task.delay(2,function()
		if img.IsLoaded then
			status.Text = "✅ Loaded"
		else
			status.Text = "❌ Blocked (external)"
			linkBubble(url)
		end
	end)
end

--------------------------------------------------
-- IMAGE GEN
--------------------------------------------------

local function generateImage(prompt)
	return "https://image.pollinations.ai/prompt/"..Http:UrlEncode(prompt)
end

--------------------------------------------------
-- SAFE SEARCH
--------------------------------------------------

local function searchImages(q)
	return {
		"https://source.unsplash.com/400x300/?"..Http:UrlEncode(q),
		"https://source.unsplash.com/401x300/?"..Http:UrlEncode(q),
		"https://source.unsplash.com/402x300/?"..Http:UrlEncode(q)
	}
end

--------------------------------------------------
-- SEND
--------------------------------------------------

local busy = false

local function sendMessage()
	if busy or box.Text == "" then return end
	busy = true

	local text = box.Text
	box.Text = ""

	textBubble("> "..text)

	task.spawn(function()

		if text:sub(1,6) == "/image" then
			local prompt = text:sub(7)
			imageBubble(generateImage(prompt))

		elseif text:sub(1,4) == "/img" then
			local q = text:sub(6)
			for _,v in ipairs(searchImages(q)) do
				imageBubble(v)
			end

		elseif text:sub(1,6) == "/fetch" then
			local url = text:sub(8)

			if isImage(url) then
				imageBubble(url)
			else
				textBubble("⚠️ Only direct images supported")
			end

		else
			textBubble("⚠️ AI disabled in this build")
		end

		busy = false
	end)
end

send.MouseButton1Click:Connect(sendMessage)
box.FocusLost:Connect(function(e)
	if e then sendMessage() end
end)

textBubble("AEGIS 🧠 Image-aware mode enabled")
