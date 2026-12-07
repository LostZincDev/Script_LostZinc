-- 💬 LostZinc Monitor - versão visual aprimorada
-- Histórico temporário em memória; não cria nem lê arquivos.

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== Remove versão anterior =====
if _G.ChatLogHub and _G.ChatLogHub.limpar then pcall(_G.ChatLogHub.limpar) end
if _G.ChatLogConn then pcall(function() _G.ChatLogConn:Disconnect() end) end
local velha = playerGui:FindFirstChild("LostZincMonitor") or playerGui:FindFirstChild("ChatLogHub")
if velha then velha:Destroy() end

local hub = { conns = {} }
_G.ChatLogHub = hub
local function conectar(sinal, fn)
	local c = sinal:Connect(fn)
	table.insert(hub.conns, c)
	return c
end

local COR = {
	fundo = Color3.fromRGB(22, 25, 23),
	card = Color3.fromRGB(29, 34, 31),
	card2 = Color3.fromRGB(35, 41, 37),
	botao = Color3.fromRGB(43, 51, 46),
	borda = Color3.fromRGB(63, 76, 66),
	texto = Color3.fromRGB(242, 247, 243),
	sub = Color3.fromRGB(155, 170, 159),
	verde = Color3.fromRGB(60, 135, 58),
	verdeClaro = Color3.fromRGB(83, 173, 78),
	verdeEscuro = Color3.fromRGB(48, 112, 49),
	amarelo = Color3.fromRGB(235, 184, 75),
}
local FONTE = Enum.Font.Gotham

local function tw(obj, props, t, estilo)
	local info = TweenInfo.new(t or 0.22, estilo or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local tween = TweenService:Create(obj, info, props)
	tween:Play()
	return tween
end
local function criar(classe, props, pai)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = pai
	return o
end
local function arredondar(o, r) criar("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function borda(o, cor)
	return criar("UIStroke", { Color = cor or COR.borda, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function efeito(btn, destaque)
	local esc = criar("UIScale", { Scale = 1 }, btn)
	local st = btn:FindFirstChildOfClass("UIStroke") or borda(btn)
	conectar(btn.MouseEnter, function()
		tw(esc, { Scale = 1.025 }, 0.16, Enum.EasingStyle.Quart)
		tw(st, { Color = COR.verdeClaro, Transparency = 0.05 }, 0.16)
	end)
	conectar(btn.MouseLeave, function()
		tw(esc, { Scale = 1 }, 0.2, Enum.EasingStyle.Quart)
		tw(st, { Color = COR.borda, Transparency = 0 }, 0.2)
	end)
	conectar(btn.MouseButton1Down, function() tw(esc, { Scale = 0.965 }, 0.07, Enum.EasingStyle.Quad) end)
	conectar(btn.MouseButton1Up, function() tw(esc, { Scale = 1.025 }, 0.12, Enum.EasingStyle.Back) end)
end

-- ===== Interface =====
local LARGURA, ALTURA = 490, 560
local gui = criar("ScreenGui", { Name = "LostZincMonitor", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)

local main = criar("Frame", {
	Size = UDim2.new(0, LARGURA, 0, ALTURA), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(1, -LARGURA / 2 - 24, 0.5, 0),
	BackgroundColor3 = COR.fundo, BorderSizePixel = 0, ClipsDescendants = true,
}, gui)
arredondar(main, 16)
local bordaPrincipal = borda(main, COR.verde)
bordaPrincipal.Thickness = 1.35
criar("UIGradient", { Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 52, 40)),
	ColorSequenceKeypoint.new(0.42, COR.fundo),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 22, 20)),
}), Rotation = 115 }, main)
local escala = criar("UIScale", { Scale = 0.88 }, main)

-- Cabeçalho
local header = criar("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1 }, main)
criar("TextLabel", {
	Size = UDim2.new(1, -210, 0, 30), Position = UDim2.new(0, 20, 0, 8), BackgroundTransparency = 1,
	Text = "LostZinc Monitor", TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 19,
}, header)
criar("TextLabel", {
    Size = UDim2.new(0, 240, 0, 18), Position = UDim2.new(0, 20, 0, 39),
    BackgroundTransparency = 1, Text = "NODE.JS THEME  •  LIVE MONITOR",
    TextColor3 = COR.sub, Font = Enum.Font.GothamMedium, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
criar("Frame", { Size = UDim2.new(1, -28, 0, 1), Position = UDim2.new(0, 16, 0, 67),
    BackgroundColor3 = COR.borda, BorderSizePixel = 0 }, main)
local btnServidores = criar("TextButton", {
	Size = UDim2.new(0, 30, 0, 27), Position = UDim2.new(1, -151, 0, 11), BackgroundColor3 = COR.botao,
	Text = "🌐", TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 14,
}, header)
arredondar(btnServidores, 6)
efeito(btnServidores)

-- Somente a conta ELMINDINGO pode visualizar e usar o teste de notificação.
local podeTestar = string.upper(player.Name) == "ELMINDINGO"
local btnTeste = criar("TextButton", {
	Size = UDim2.new(0, 43, 0, 27), Position = UDim2.new(1, -116, 0, 11), BackgroundColor3 = COR.botao,
	Text = "TESTE", TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 10,
	Visible = podeTestar,
}, header)
arredondar(btnTeste, 6)
if podeTestar then efeito(btnTeste) end

local btnMin = criar("TextButton", {
	Size = UDim2.new(0, 26, 0, 27), Position = UDim2.new(1, -37, 0, 11), BackgroundColor3 = COR.botao,
	Text = "–", TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 16,
}, header)
arredondar(btnMin, 6)
efeito(btnMin)
local btnFechar = criar("TextButton", {
	Size = UDim2.new(0, 26, 0, 27), Position = UDim2.new(1, -68, 0, 11), BackgroundColor3 = COR.botao,
	Text = "×", TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 16,
}, header)
arredondar(btnFechar, 6)
efeito(btnFechar)

-- Barra de filtro e botões
local barra = criar("Frame", { Size = UDim2.new(1, -32, 0, 38), Position = UDim2.new(0, 16, 0, 84), BackgroundTransparency = 1 }, main)
local filtro = criar("TextBox", {
	Size = UDim2.new(1, -158, 1, 0), BackgroundColor3 = COR.card, Text = "", PlaceholderText = "filtrar (nome ou texto)",
	PlaceholderColor3 = COR.sub, TextColor3 = COR.verde, Font = FONTE, TextSize = 12, ClearTextOnFocus = false,
	TextXAlignment = Enum.TextXAlignment.Left,
}, barra)
arredondar(filtro, 6)
criar("UIPadding", { PaddingLeft = UDim.new(0, 8) }, filtro)
local stFiltro = borda(filtro)
conectar(filtro.Focused, function() tw(stFiltro, { Color = COR.verde }, 0.15) end)
conectar(filtro.FocusLost, function() tw(stFiltro, { Color = COR.borda }, 0.15) end)

local btnPausa = criar("TextButton", {
	Size = UDim2.new(0, 70, 0, 30), Position = UDim2.new(1, -148, 0, 4), BackgroundColor3 = COR.botao,
	Text = "⏸ Pausa", TextColor3 = COR.texto, Font = FONTE, TextSize = 12,
}, barra)
arredondar(btnPausa, 5)
efeito(btnPausa)
local btnLimpar = criar("TextButton", {
	Size = UDim2.new(0, 70, 0, 30), Position = UDim2.new(1, -70, 0, 4), BackgroundColor3 = COR.botao,
	Text = "🗑 Limpar", TextColor3 = COR.texto, Font = FONTE, TextSize = 12,
}, barra)
arredondar(btnLimpar, 5)
efeito(btnLimpar)

-- Lista de mensagens
local listaCard = criar("Frame", {
	Size = UDim2.new(1, -32, 1, -184), Position = UDim2.new(0, 16, 0, 132), BackgroundColor3 = COR.card,
}, main)
arredondar(listaCard, 13)
local listaStroke = borda(listaCard, COR.borda)
listaStroke.Transparency = 0.18
criar("UIGradient", { Color = ColorSequence.new(COR.card2, COR.card), Rotation = 90 }, listaCard)
local lista = criar("ScrollingFrame", {
	Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollBarThickness = 5, ScrollBarImageColor3 = COR.verde,
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, listaCard)
criar("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, lista)
criar("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 8) }, lista)

-- Rodapé com contador
local lblRodape = criar("TextLabel", {
	Size = UDim2.new(0.38, 0, 0, 26), Position = UDim2.new(0, 18, 1, -39), BackgroundTransparency = 1,
	Text = "0 MENSAGENS  •  AO VIVO", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = COR.sub, Font = FONTE, TextSize = 11,
}, main)

local podeConfigurarAlertas = string.upper(player.Name) == "ELMINDINGO"

local btnSistema = criar("TextButton", {
	Size = UDim2.new(0, 128, 0, 28), Position = UDim2.new(1, podeConfigurarAlertas and -146 or -18, 1, -40), BackgroundColor3 = COR.verdeEscuro,
	Text = "🔔 Só sistema: ON", TextColor3 = Color3.new(1, 1, 1), Font = FONTE, TextSize = 12,
}, main)
arredondar(btnSistema, 6)
efeito(btnSistema, true)

local btnAlertas = criar("TextButton", {
	Size = UDim2.new(0, 92, 0, 28), Position = UDim2.new(1, -246, 1, -40),
	BackgroundColor3 = COR.botao, Text = "⚙ Alertas", TextColor3 = COR.texto,
	Font = FONTE, TextSize = 11, Visible = podeConfigurarAlertas,
}, main)
arredondar(btnAlertas, 6)
if podeConfigurarAlertas then efeito(btnAlertas) end

-- Todos recebem os alertas de todos os Divinos; somente ELMINDINGO pode alterar isso.
local alertasAtivos = {
	Curupirinha = true,
	Orugrau = true,
}
local painelAlertas = criar("Frame", {
	Size = UDim2.new(0, 292, 0, 178), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = COR.card,
	BorderSizePixel = 0, Visible = false, ZIndex = 20,
}, main)
arredondar(painelAlertas, 10)
local bordaAlertas = borda(painelAlertas, COR.verde)
bordaAlertas.Thickness = 1.3
criar("UIGradient", { Color = ColorSequence.new(COR.card2, COR.card), Rotation = 90 }, painelAlertas)
criar("TextLabel", {
	Size = UDim2.new(1, -44, 0, 28), Position = UDim2.new(0, 14, 0, 9),
	BackgroundTransparency = 1, Text = "ALERTAS NO CELULAR",
	TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
}, painelAlertas)
local fecharAlertas = criar("TextButton", {
	Size = UDim2.new(0, 25, 0, 25), Position = UDim2.new(1, -34, 0, 7),
	BackgroundColor3 = COR.botao, Text = "×", TextColor3 = COR.texto,
	Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 21,
}, painelAlertas)
arredondar(fecharAlertas, 5)
local function criarOpcaoAlerta(nome, descricao, y)
	criar("TextLabel", {
		Size = UDim2.new(1, -100, 0, 22), Position = UDim2.new(0, 14, 0, y),
		BackgroundTransparency = 1, Text = nome, TextColor3 = COR.texto,
		Font = Enum.Font.GothamSemibold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21,
	}, painelAlertas)
	criar("TextLabel", {
		Size = UDim2.new(1, -100, 0, 17), Position = UDim2.new(0, 14, 0, y + 19),
		BackgroundTransparency = 1, Text = descricao, TextColor3 = COR.sub,
		Font = FONTE, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 21,
	}, painelAlertas)
	local botao = criar("TextButton", {
		Size = UDim2.new(0, 66, 0, 26), Position = UDim2.new(1, -80, 0, y + 5),
		BackgroundColor3 = COR.verdeEscuro, Text = "ON",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold,
		TextSize = 11, ZIndex = 21,
	}, painelAlertas)
	arredondar(botao, 6)
	local function atualizar()
		local ativo = alertasAtivos[nome]
		botao.Text = ativo and "ON" or "OFF"
		tw(botao, { BackgroundColor3 = ativo and COR.verdeEscuro or COR.botao }, 0.15)
	end
	conectar(botao.MouseButton1Click, function()
		alertasAtivos[nome] = not alertasAtivos[nome]
		atualizar()
	end)
	atualizar()
end
if podeConfigurarAlertas then
	criarOpcaoAlerta("Curupirinha", "Notificar quando for anunciada", 45)
	criarOpcaoAlerta("Orugrau", "Notificar quando for anunciado", 94)
	conectar(btnAlertas.MouseButton1Click, function()
		if not podeConfigurarAlertas or string.upper(player.Name) ~= "ELMINDINGO" then return end
		painelAlertas.Visible = not painelAlertas.Visible
		if painelAlertas.Visible then
			painelAlertas.Position = UDim2.new(0.5, 0, 0.5, 8)
			painelAlertas.BackgroundTransparency = 0.08
			tw(painelAlertas, { Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundTransparency = 0 }, 0.2, Enum.EasingStyle.Quart)
		end
	end)
	conectar(fecharAlertas.MouseButton1Click, function()
		if podeConfigurarAlertas then painelAlertas.Visible = false end
	end)
end

local minimizado = false
local vistaServidores = false

-- ===== Aba de servidores públicos =====
local painelServidores = criar("Frame", {
	Size = UDim2.new(1, -32, 1, -100), Position = UDim2.new(0, 16, 0, 84),
	BackgroundTransparency = 1, Visible = false,
}, main)

local btnAtualizarServidores = criar("TextButton", {
	Size = UDim2.new(0, 116, 0, 32), Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = COR.verdeEscuro, Text = "↻ Atualizar",
	TextColor3 = Color3.new(1, 1, 1), Font = FONTE, TextSize = 12,
}, painelServidores)
arredondar(btnAtualizarServidores, 5)
efeito(btnAtualizarServidores, true)

local lblStatusServidores = criar("TextLabel", {
	Size = UDim2.new(1, -128, 0, 32), Position = UDim2.new(0, 128, 0, 0),
	BackgroundTransparency = 1, Text = "Clique em Atualizar para buscar",
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = COR.sub,
	Font = FONTE, TextSize = 11, TextWrapped = true,
}, painelServidores)

-- Entrada direta na instância em que um jogador está (pelo nome de usuário).
local campoAmigo = criar("TextBox", {
	Size = UDim2.new(1, -190, 0, 30), Position = UDim2.new(0, 0, 0, 40),
	BackgroundColor3 = COR.card, Text = "", PlaceholderText = "Nick do amigo",
	PlaceholderColor3 = COR.sub, TextColor3 = COR.texto, Font = FONTE,
	TextSize = 11, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, painelServidores)
arredondar(campoAmigo, 6)
criar("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 7) }, campoAmigo)
borda(campoAmigo, COR.borda)

local btnEntrarAmigo = criar("TextButton", {
	Size = UDim2.new(0, 178, 0, 30), Position = UDim2.new(1, -178, 0, 40),
	BackgroundColor3 = COR.verdeEscuro, Text = "ENTRAR PELO AMIGO",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 10,
}, painelServidores)
arredondar(btnEntrarAmigo, 6)
efeito(btnEntrarAmigo, true)

local cardServidores = criar("Frame", {
	Size = UDim2.new(1, 0, 1, -82), Position = UDim2.new(0, 0, 0, 82),
	BackgroundColor3 = COR.card,
}, painelServidores)
arredondar(cardServidores, 13)
local serverStroke = borda(cardServidores, COR.borda)
serverStroke.Transparency = 0.18
criar("UIGradient", { Color = ColorSequence.new(COR.card2, COR.card), Rotation = 90 }, cardServidores)

local listaServidores = criar("ScrollingFrame", {
	Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
	ScrollBarImageColor3 = COR.verdeEscuro, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, cardServidores)
criar("UIListLayout", {
	Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
}, listaServidores)
criar("UIPadding", {
	PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
	PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
}, listaServidores)

local servidoresEncontrados = {}
local buscandoServidores = false

-- Alterna entre a vista do chat e a lista de servidores; esconde o corpo ao minimizar
local function aplicarVista()
	local corpoVisivel = not minimizado
	local vistaChat = not vistaServidores
	barra.Visible = corpoVisivel and vistaChat
	listaCard.Visible = corpoVisivel and vistaChat
	btnSistema.Visible = corpoVisivel and vistaChat
	lblRodape.Visible = corpoVisivel and vistaChat
	painelServidores.Visible = corpoVisivel and vistaServidores
	if not (corpoVisivel and vistaChat) then painelAlertas.Visible = false end
end
conectar(btnServidores.MouseButton1Click, function()
	vistaServidores = not vistaServidores
	btnServidores.Text = vistaServidores and "💬" or "🌐"
	aplicarVista()
end)

-- ===== Consulta e entrada em servidores públicos =====
local TeleportService = game:GetService("TeleportService")
local servidorRequest = request or http_request

local function limparListaServidores()
	for _, item in ipairs(listaServidores:GetChildren()) do
		if item:IsA("Frame") then item:Destroy() end
	end
end

local function criarCartaoServidor(dados, indice)
	local linha = criar("Frame", {
		Size = UDim2.new(1, -2, 0, 74),
		BackgroundColor3 = COR.card2, BorderSizePixel = 0, LayoutOrder = indice,
	}, listaServidores)
	arredondar(linha, 11)
	local linhaStroke = borda(linha, COR.borda)
	linhaStroke.Transparency = 0.25
	criar("UIGradient", { Color = ColorSequence.new(COR.card2, COR.botao), Rotation = 0 }, linha)

	local jogadores = tonumber(dados.playing) or 0
	local limite = tonumber(dados.maxPlayers) or 0
	local idServidor = tostring(dados.id or "")

	local tituloServidor = criar("TextLabel", {
		Size = UDim2.new(1, -100, 0, 24), Position = UDim2.new(0, 12, 0, 7),
		BackgroundTransparency = 1,
		Text = string.format("Servidor %02d  ·  %d/%d jogadores", indice, jogadores, limite),
		TextColor3 = COR.texto, Font = Enum.Font.GothamBold, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, linha)

	criar("TextLabel", {
		Name = "ServerIdLabel",
		Size = UDim2.new(1, -92, 0, 16), Position = UDim2.new(0, 12, 0, 35),
		BackgroundTransparency = 1, Text = "ID: " .. idServidor,
		TextColor3 = COR.sub, Font = FONTE, TextSize = 9,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, linha)

	local entrar = criar("TextButton", {
		Size = UDim2.new(0, 72, 0, 30), Position = UDim2.new(1, -84, 0.5, -15),
		BackgroundColor3 = COR.verdeEscuro, Text = "ENTRAR",
		TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 10,
	}, linha)
	arredondar(entrar, 6)
	efeito(entrar, true)

	conectar(entrar.MouseButton1Click, function()
		if idServidor == "" then return end
		entrar.Text = "..."
		local ok, erro = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, idServidor, player)
		end)
		if ok then
			entrar.Text = "INDO..."
		else
			entrar.Text = "ERRO"
			warn("[LostZinc Monitor] Não foi possível entrar no servidor:", erro)
			task.delay(2, function()
				if entrar and entrar.Parent then entrar.Text = "ENTRAR" end
			end)
		end
	end)
end

local function atualizarServidores()
	if buscandoServidores then return end
	buscandoServidores = true
	btnAtualizarServidores.Text = "Buscando..."
	lblStatusServidores.Text = "Consultando servidores públicos..."
	limparListaServidores()
	servidoresEncontrados = {}

	task.spawn(function()
		local ok, resultado = pcall(function()
			if type(servidorRequest) ~= "function" then
				error("Seu executor não disponibiliza request/http_request.")
			end

			local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
				.. "/servers/Public?sortOrder=Asc&limit=100"
			local resposta = servidorRequest({ Url = url, Method = "GET" })
			local corpo = resposta and (resposta.Body or resposta.body)
			if type(corpo) ~= "string" then
				error("A API não retornou um corpo de resposta válido.")
			end

			local json = HttpService:JSONDecode(corpo)
			if type(json.data) ~= "table" then
				error("Resposta inesperada da API de servidores.")
			end
			return json.data
		end)

		if ok then
			for _, dados in ipairs(resultado) do
				if dados.id and dados.id ~= game.JobId then
					table.insert(servidoresEncontrados, dados)
				end
			end

			table.sort(servidoresEncontrados, function(a, b)
				return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
			end)

			for indice, dados in ipairs(servidoresEncontrados) do
				criarCartaoServidor(dados, indice)
			end

			lblStatusServidores.Text = #servidoresEncontrados
				.. " servidores encontrados (ordenados pelos mais vazios)."
			if #servidoresEncontrados == 0 then
				lblStatusServidores.Text = "Nenhum outro servidor público apareceu nesta consulta."
			end
		else
			lblStatusServidores.Text = "Falha ao buscar. Veja o console (F9)."
			warn("[LostZinc Monitor] Erro ao consultar servidores:", resultado)
		end

		btnAtualizarServidores.Text = "↻ Atualizar"
		buscandoServidores = false
	end)
end

conectar(btnAtualizarServidores.MouseButton1Click, atualizarServidores)

-- Busca o usuário pelo nick e consulta a presença para descobrir a instância atual.
local entrandoPeloAmigo = false
conectar(btnEntrarAmigo.MouseButton1Click, function()
	if entrandoPeloAmigo then return end
	local nick = campoAmigo.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if nick == "" then
		lblStatusServidores.Text = "Digite o nome de usuário do amigo."
		return
	end
	if type(servidorRequest) ~= "function" then
		lblStatusServidores.Text = "Seu executor não oferece suporte a requisições HTTP."
		return
	end

	entrandoPeloAmigo = true
	btnEntrarAmigo.Text = "PROCURANDO..."
	lblStatusServidores.Text = "Procurando @" .. nick .. " no Roblox..."

	task.spawn(function()
		local ok, resultado = pcall(function()
			local respostaUsuario = servidorRequest({
				Url = "https://users.roblox.com/v1/usernames/users",
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({ usernames = { nick }, excludeBannedUsers = false }),
			})
			local corpoUsuario = respostaUsuario and (respostaUsuario.Body or respostaUsuario.body)
			if type(corpoUsuario) ~= "string" then error("Não foi possível consultar esse usuário.") end
			local dadosUsuario = HttpService:JSONDecode(corpoUsuario)
			local usuario = dadosUsuario.data and dadosUsuario.data[1]
			if not usuario or not usuario.id then error("Nick não encontrado. Use o nome de usuário, não o nome de exibição.") end

			local respostaPresenca = servidorRequest({
				Url = "https://presence.roblox.com/v1/presence/users",
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({ userIds = { usuario.id } }),
			})
			local corpoPresenca = respostaPresenca and (respostaPresenca.Body or respostaPresenca.body)
			if type(corpoPresenca) ~= "string" then error("Não foi possível consultar a presença do jogador.") end
			local dadosPresenca = HttpService:JSONDecode(corpoPresenca)
			local presenca = dadosPresenca.userPresences and dadosPresenca.userPresences[1]
			if not presenca or tonumber(presenca.userPresenceType) ~= 2 then
				error("@" .. tostring(usuario.name or nick) .. " não está em uma experiência agora.")
			end
			if not presenca.placeId or not presenca.gameId or presenca.gameId == "" then
				error("O Roblox não disponibilizou a instância desse jogador.")
			end
			return { nome = usuario.name or nick, placeId = tonumber(presenca.placeId), jobId = presenca.gameId }
		end)

		if ok then
			lblStatusServidores.Text = "Entrando na instância de @" .. resultado.nome .. "..."
			btnEntrarAmigo.Text = "CONECTANDO..."
			local teleporteOk, erroTeleporte = pcall(function()
				TeleportService:TeleportToPlaceInstance(resultado.placeId, resultado.jobId, player)
			end)
			if not teleporteOk then
				lblStatusServidores.Text = "Falha ao teleportar. A instância pode ser privada ou estar cheia."
				warn("[LostZinc Monitor] Falha ao entrar pelo amigo:", erroTeleporte)
			end
		else
			lblStatusServidores.Text = tostring(resultado)
		end

		task.wait(2)
		if btnEntrarAmigo and btnEntrarAmigo.Parent then btnEntrarAmigo.Text = "ENTRAR PELO AMIGO" end
		entrandoPeloAmigo = false
	end)
end)

-- ===== Mensagens =====
local MAX = 200
local entradas = {}
local pausado = false
local soSistema = true -- mostra só mensagens de sistema
local ordem = 0

local function escapar(s)
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function corDoNome(nome)
	local h = 0
	for i = 1, #nome do h = (h * 31 + nome:byte(i)) % 360 end
	return Color3.fromHSV(h / 360, 0.5, 1)
end

local function passaFiltro(e)
	if soSistema and not e.sistema then return false end
	local f = filtro.Text:lower()
	if f == "" then return true end
	return e.nome:lower():find(f, 1, true) ~= nil or e.plano:lower():find(f, 1, true) ~= nil
end

local function atualizarRodape()
	lblRodape.Text = string.upper(tostring(#entradas)) .. " MENSAGENS  •  " .. (pausado and "PAUSADO" or "AO VIVO")
end

local function criarLinha(e, animar)
	ordem += 1
	local l = criar("TextLabel", {
		Size = UDim2.new(1, -2, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		RichText = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = COR.texto, LayoutOrder = ordem,
		Text = string.format('<font color="#8b949e">%s</font> <font color="#%s"><b>%s</b></font>: %s',
			e.hora, corDoNome(e.nome):ToHex(), escapar(e.nome), e.sistema and e.texto or escapar(e.texto)),
		TextTransparency = animar and 1 or 0,
	}, lista)
	if animar then
		l.Position = UDim2.new(0, 5, 0, 0)
		tw(l, { TextTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, 0.24, Enum.EasingStyle.Quart)
	end
	return l
end

local function descerAoFim()
	task.delay(0.05, function()
		lista.CanvasPosition = Vector2.new(0, 100000)
	end)
end

local function limparLinhas()
	for _, c in ipairs(lista:GetChildren()) do
		if c:IsA("TextLabel") then c:Destroy() end
	end
end

local function renderizar()
	limparLinhas()
	for _, e in ipairs(entradas) do
		if passaFiltro(e) then criarLinha(e, false) end
	end
	descerAoFim()
end

local function adicionar(nome, texto, sistema)
	if pausado then return end
	local e = {
		nome = nome, texto = texto, sistema = sistema, hora = os.date("%H:%M:%S"),
		plano = (texto:gsub("<[^>]+>", "")), -- texto sem tags, usado no filtro
	}
	table.insert(entradas, e)
	if #entradas > MAX then
		table.remove(entradas, 1)
		local primeiro
		for _, c in ipairs(lista:GetChildren()) do
			if c:IsA("TextLabel") and (not primeiro or c.LayoutOrder < primeiro.LayoutOrder) then primeiro = c end
		end
		if primeiro then primeiro:Destroy() end
	end
	if passaFiltro(e) then
		-- só desce sozinho se você já estava perto do fim
		local pertoDoFim = lista.CanvasPosition.Y + lista.AbsoluteWindowSize.Y >= lista.AbsoluteCanvasSize.Y - 40
		criarLinha(e, true)
		if pertoDoFim then descerAoFim() end
	end
	atualizarRodape()
end

-- ===== Leitura do chat =====
if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then
	adicionar("Sistema", "Este jogo usa o chat antigo; só o TextChatService é lido por este painel.", true)
end

-- ===== Alerta ntfy: somente mensagens do sistema com "Curupirinha" =====
-- Este é o mesmo tópico configurado no aplicativo ntfy.
local NTFY_TOPICO = "GabrielFerraz123"
local ntfyRequest = request or http_request

local function enviarNtfy(titulo, corpo)
	if type(ntfyRequest) ~= "function" then
		warn("[LostZinc Monitor] request/http_request não está disponível neste executor.")
		return false
	end

	local ok, resposta = pcall(function()
		return ntfyRequest({
			Url = "https://ntfy.sh/" .. NTFY_TOPICO,
			Method = "POST",
			Headers = {
				["Content-Type"] = "text/plain; charset=utf-8",
				["Title"] = titulo,
				["Priority"] = "urgent",
				["Tags"] = "rotating_light"
			},
			Body = corpo
		})
	end)

	if ok then
		print("[LostZinc Monitor] Notificação enviada ao ntfy.")
		return true
	else
		warn("[LostZinc Monitor] Falha ao enviar alerta ntfy:", resposta)
		return false
	end
end

-- Botão de teste restrito à conta ELMINDINGO (verificação também no clique).
conectar(btnTeste.MouseButton1Click, function()
	if not podeTestar or string.upper(player.Name) ~= "ELMINDINGO" then return end
	task.spawn(function()
		local identificacaoCliente = string.format(
			"Cliente: %s (@%s)\nPlaceId: %s\nServidor (JobId): %s",
			player.DisplayName, player.Name, tostring(game.PlaceId), tostring(game.JobId)
		)
		local enviado = enviarNtfy(
			"TESTE - LOSTZINC MONITOR",
			"Teste concluído: o LostZinc Monitor conseguiu enviar uma notificação ao ntfy.\n\n" .. identificacaoCliente
		)
		if enviado then
			btnTeste.Text = "OK!"
			task.delay(2, function()
				if btnTeste and btnTeste.Parent then btnTeste.Text = "TESTE" end
			end)
		else
			btnTeste.Text = "ERRO"
			task.delay(2, function()
				if btnTeste and btnTeste.Parent then btnTeste.Text = "TESTE" end
			end)
		end
	end)
end)

_G.ChatLogConn = TextChatService.MessageReceived:Connect(function(msg)
	local src = msg.TextSource
	local autor = src and Players:GetPlayerByUserId(src.UserId)
	local sistema = autor == nil

	-- Os alertas são independentes dos filtros visuais do chat.
	if sistema then
		local textoMinusculo = msg.Text:lower()
		local divinoEncontrado
		if alertasAtivos.Curupirinha and textoMinusculo:find("curupirinha", 1, true) then
			divinoEncontrado = "Curupirinha"
		elseif alertasAtivos.Orugrau and textoMinusculo:find("orugrau", 1, true) then
			divinoEncontrado = "Orugrau"
		end

		if divinoEncontrado then
			task.spawn(function()
				local identificacaoCliente = string.format(
					"Cliente: %s (@%s)\nPlaceId: %s\nServidor (JobId): %s",
					player.DisplayName, player.Name, tostring(game.PlaceId), tostring(game.JobId)
				)
				enviarNtfy(
					(divinoEncontrado == "Curupirinha" and "CURUPIRINHA ENCONTRADA" or "ORUGRAU ENCONTRADO"),
					"O sistema do Roblox anunciou: " .. msg.Text .. "\n\n" .. identificacaoCliente
				)
			end)
		end
	end

	-- Mantém o registro normal de todas as mensagens no Hub.
	adicionar(autor and autor.Name or "Sistema", msg.Text, sistema)
end)
table.insert(hub.conns, _G.ChatLogConn)

-- ===== Botões =====
conectar(btnPausa.MouseButton1Click, function()
	pausado = not pausado
	btnPausa.Text = pausado and "▶ Voltar" or "⏸ Pausa"
	tw(btnPausa, { BackgroundColor3 = pausado and COR.amarelo or COR.botao }, 0.2)
	tw(btnPausa, { TextColor3 = pausado and Color3.new(0, 0, 0) or COR.texto }, 0.2)
	atualizarRodape()
end)
conectar(btnLimpar.MouseButton1Click, function()
	entradas = {}
	limparLinhas()
	atualizarRodape()
end)
conectar(filtro:GetPropertyChangedSignal("Text"), renderizar)

conectar(btnSistema.MouseButton1Click, function()
	soSistema = not soSistema
	btnSistema.Text = soSistema and "🔔 Só sistema: ON" or "🔔 Só sistema: OFF"
	tw(btnSistema, { BackgroundColor3 = soSistema and COR.verdeEscuro or COR.botao }, 0.2)
	renderizar()
end)

-- Fechar (tecla H abre de novo) e minimizar
local visivel = true
local function mostrar(v)
	visivel = v
	if v then
		main.Visible = true
		escala.Scale = 0.85
		tw(escala, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
	else
		tw(escala, { Scale = 0.85 }, 0.15)
		task.delay(0.15, function() if not visivel then main.Visible = false end end)
	end
end
conectar(btnFechar.MouseButton1Click, function() mostrar(false) end)
conectar(UserInputService.InputBegan, function(i, processado)
	if not processado and i.KeyCode == Enum.KeyCode.C and UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) then
		mostrar(not visivel)
	end
end)

local alturaAtual = ALTURA
conectar(btnMin.MouseButton1Click, function()
	minimizado = not minimizado
	btnMin.Text = minimizado and "+" or "–"
	if minimizado then
		task.delay(0.2, function()
			if minimizado then aplicarVista() end
		end)
	else
		aplicarVista()
	end
	local nova = minimizado and 46 or ALTURA
	local dy = (nova - alturaAtual) / 2
	alturaAtual = nova
	local p = main.Position
	tw(main, {
		Size = UDim2.new(0, LARGURA, 0, nova),
		Position = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset + dy),
	}, 0.42, Enum.EasingStyle.Quart)
end)

-- Arrastar a janela
local arrastando, inicioMouse, inicioPos = false, nil, nil
conectar(header.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastando, inicioMouse, inicioPos = true, i.Position, main.Position
	end
end)
conectar(UserInputService.InputChanged, function(i)
	if arrastando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - inicioMouse
		main.Position = UDim2.new(inicioPos.X.Scale, inicioPos.X.Offset + d.X, inicioPos.Y.Scale, inicioPos.Y.Offset + d.Y)
	end
end)
conectar(UserInputService.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		arrastando = false
	end
end)

hub.limpar = function()
	for _, c in ipairs(hub.conns) do pcall(function() c:Disconnect() end) end
	if gui then gui:Destroy() end
end

tw(escala, { Scale = 1 }, 0.52, Enum.EasingStyle.Quart)
atualizarRodape()
print("💬 LostZinc Monitor ligado! Alt+C esconde/mostra.")