/* Protótipo descartável do novo modelo. Estado só na memória. */
const HOJE = "2026-12-23";
const FORMAS = [
  ["Dinheiro", 0], ["Pix", 49], ["Débito", 143], ["Crédito à vista", 336],
  ["Crédito 2x", 738], ["Crédito 3x", 897], ["Crédito 4x", 963],
];
let tiposCusto = ["Frete", "Material", "Taxa de feira", "Embalagem", "Transporte", "Alimentação"];
const ABAS = ["Venda", "Lucro", "Movimentação", "Compra", "Custo"];
const ABAS_CURTAS = ["Venda", "Lucro", "Movim.", "Compra", "Custo"];

const money = (c) => (c / 100).toLocaleString("pt-BR", { style: "currency", currency: "BRL" });
const moneySinal = (c) => (c < 0 ? "− " + money(-c) : money(c));
const dataBr = (iso) => iso.slice(8, 10) + "/" + iso.slice(5, 7) + "/" + iso.slice(2, 4);
const pecasTxt = (n) => n + (Number(n) === 1 ? " peça" : " peças");
function presetAtivo(de, ate, i) {
  if (i === 0) return de === "2026-12-01" && ate === "2026-12-15";
  if (i === 1) return de === "2026-12-16" && ate === "2026-12-31";
  return de === "2026-12-01" && ate === "2026-12-31";
}
function botoesPreset(tela, de, ate) {
  return [0, 1, 2].map((i) => `<button type="button" class="${presetAtivo(de, ate, i) ? "on" : ""}" onclick="preset('${tela}', ${i})">${["1ª quinzena", "2ª quinzena", "Mês inteiro"][i]}</button>`).join("");
}
function cartaoIntervalo(tela, de, ate, aviso) {
  return `<div class="card"><h2>Intervalo</h2><div class="pills">${botoesPreset(tela, de, ate)}</div>
    <div class="pair"><label class="field">De<input id="${tela}-de" type="date" value="${de}" onchange="aplicarDatas('${tela}', this.value, document.getElementById('${tela}-ate').value)"></label>
    <label class="field">Até<input id="${tela}-ate" type="date" value="${ate}" onchange="aplicarDatas('${tela}', document.getElementById('${tela}-de').value, this.value)"></label></div>
    <p class="muted">Período livre: de ${dataBr(de)} a ${dataBr(ate)}. Vale qualquer intervalo, inclusive maior que a quinzena ou o mês.</p>
    ${aviso ? `<p class="warn">${aviso}</p>` : ""}</div>`;
}
const cents = (txt) => {
  const n = Number(String(txt).replace(/\./g, "").replace(",", "."));
  return Number.isFinite(n) ? Math.round(n * 100) : 0;
};
const taxaSobre = (bruto, bps) => (bruto <= 0 || bps <= 0 ? 0 : Math.floor((bruto * bps + 5000) / 10000));

let tipos = [
  { id: "brinco", nome: "Brinco" },
  { id: "pulseira", nome: "Pulseira" },
];
let compras = [
  { id: "c1", data: "2026-12-20", linhas: [
    { categoriaId: "brinco", valorUnitarioCentavos: 300, qtdDourado: 120, qtdPrateado: 80 },
    { categoriaId: "brinco", valorUnitarioCentavos: 200, qtdDourado: 300, qtdPrateado: 200 },
    { categoriaId: "pulseira", valorUnitarioCentavos: 450, qtdDourado: 40, qtdPrateado: 20 },
  ]},
];
let vendas = [
  { id: "v1", data: "2026-12-21", forma: "Pix", taxaBps: 49, descontoCentavos: 0, cancelada: false, motivoCancelamento: "",
    itens: [
      { categoriaId: "brinco", valorCompraUnitarioCentavos: 300, acabamento: "dourado", quantidade: 30, valorVendaUnitarioCentavos: 800 },
      { categoriaId: "brinco", valorCompraUnitarioCentavos: 300, acabamento: "prateado", quantidade: 15, valorVendaUnitarioCentavos: 800 },
      { categoriaId: "brinco", valorCompraUnitarioCentavos: 200, acabamento: "dourado", quantidade: 8, valorVendaUnitarioCentavos: 700 },
      { categoriaId: "brinco", valorCompraUnitarioCentavos: 200, acabamento: "prateado", quantidade: 4, valorVendaUnitarioCentavos: 700 },
      { categoriaId: "pulseira", valorCompraUnitarioCentavos: 450, acabamento: "dourado", quantidade: 10, valorVendaUnitarioCentavos: 1500 },
      { categoriaId: "pulseira", valorCompraUnitarioCentavos: 450, acabamento: "prateado", quantidade: 8, valorVendaUnitarioCentavos: 1500 },
    ]},
];
let custos = [{ id: "k1", data: "2026-12-22", tipo: "Taxa de feira", valorCentavos: 8000 }];
let reparticao = { investir: 50, reservar: 30, retirar: 20 };

let page = 0;
let compraLinhas = [novaLinhaCompra()];
let compraData = HOJE;
let vendaItens = [novaItemVenda()];
let vendaData = HOJE;
let vendaForma = "Crédito à vista";
let vendaTaxaBps = 336;
let vendaTaxaTexto = "3,36";
let vendaDescPct = 0;
let vendaDescPctTexto = "0";
let vendaDescFixo = 0;
let vendaDescFixoTexto = "";
let filtroTipo = "todos";
let lucroDe = "2026-12-16";
let lucroAte = "2026-12-31";
let lucroAvisoDatas = "";
let movDe = "2026-12-16";
let movAte = "2026-12-31";
let movAvisoDatas = "";
let editandoLista = false;
let editandoCusto = false;
let gruposFechados = new Set(["pulseira|450"]);
let custoTipo = "";
let custoValor = 0;
let custoTexto = "";
let custoData = HOJE;
let reparticaoTexto = { investir: "50", reservar: "30", retirar: "20" };
let avisoReparticao = "";

function novaLinhaCompra() {
  return { categoriaId: "", busca: "", valor: "", qtdDourado: 0, qtdPrateado: 0, aberto: false };
}
function novaItemVenda() {
  return { chave: "", qtdDourado: 0, qtdPrateado: 0, vendaUnit: "" };
}
function qtdPeca(item) {
  return Number(item.qtdDourado || 0) + Number(item.qtdPrateado || 0);
}
function nomeTipo(id) {
  return (tipos.find((t) => t.id === id) || { nome: id }).nome;
}
function iconeTipo(id) {
  const nome = nomeTipo(id).toLowerCase();
  let desenho = `<circle cx="12" cy="12" r="6.5"/>`;
  if (nome.includes("pulseira") || nome.includes("bracelete")) {
    desenho = `<path d="M3 13c0-6 17-13 18-6 2 7-17 17-18 9z"/><path d="M4 15c4 1 13-4 16-9"/>`;
  } else if (nome.includes("brinco")) {
    desenho = `<path d="M7 4c-7 2-5 16 1 15 6-1 5-12 0-13"/><path d="M16 3c-5 1-4 9-1 13s8-1 7-7c-.5-3-2-5-4-5"/>`;
  } else if (nome.includes("corrente")) {
    desenho = `<path d="M3 4c1 9 5 15 9 15s9-9 10-15"/><path d="M2 4c1 8 5 12 10 12s9-4 10-12"/><path d="M10 18l2 4 2-4"/>`;
  } else if (nome.includes("anel") || nome.includes("anéis") || nome.includes("aneis")) {
    desenho = `<path d="M7 11a7 7 0 1 0 10 0"/><path d="M7 6l3-3h4l3 3-5 6z"/><path d="M7 6h10"/>`;
  }
  return `<span class="tile" aria-hidden="true"><svg viewBox="0 0 24 24">${desenho}</svg></span>`;
}
function gruposEstoque() {
  const mapa = new Map();
  const chave = (cat, valor, acab) => cat + "|" + valor + "|" + acab;
  for (const compra of compras) {
    for (const linha of compra.linhas) {
      for (const acab of ["dourado", "prateado"]) {
        const q = acab === "dourado" ? linha.qtdDourado : linha.qtdPrateado;
        if (!q) continue;
        const k = chave(linha.categoriaId, linha.valorUnitarioCentavos, acab);
        mapa.set(k, (mapa.get(k) || 0) + q);
      }
    }
  }
  for (const venda of vendas) {
    if (venda.cancelada) continue;
    for (const item of venda.itens) {
      const k = chave(item.categoriaId, item.valorCompraUnitarioCentavos, item.acabamento);
      mapa.set(k, (mapa.get(k) || 0) - item.quantidade);
    }
  }
  return mapa;
}
function saldo(cat, valor, acab) {
  return gruposEstoque().get(cat + "|" + valor + "|" + acab) || 0;
}
function pecasDisponiveis() {
  const vistos = new Map();
  for (const compra of compras) {
    for (const linha of compra.linhas) {
      const k = linha.categoriaId + "|" + linha.valorUnitarioCentavos;
      if (!vistos.has(k)) vistos.set(k, { categoriaId: linha.categoriaId, valor: linha.valorUnitarioCentavos });
    }
  }
  return [...vistos.values()];
}
function brutoVenda(itens) {
  return itens.reduce((s, i) => s + cents(i.vendaUnit) * qtdPeca(i), 0);
}
function liquidoDe(venda) {
  const bruto = venda.itens.reduce((s, i) => s + i.valorVendaUnitarioCentavos * i.quantidade, 0);
  const taxa = taxaSobre(bruto, venda.taxaBps);
  return { bruto, taxa, liquido: bruto - venda.descontoCentavos - taxa };
}
function noIntervalo(data, de, ate) { return data >= de && data <= ate; }
function vendasAtivas() { return vendas.filter((v) => !v.cancelada); }
function msg(t) {
  const el = document.querySelector("#toast");
  el.textContent = t;
  el.style.display = "block";
  clearTimeout(window.tm);
  window.tm = setTimeout(() => { el.style.display = "none"; }, 2600);
}
function go(i) { page = i; render(); window.scrollTo(0, 0); }

function renderNav() {
  const estreita = window.innerWidth <= 740;
  nav.innerHTML = ABAS.map((nome, i) => {
    const rotulo = estreita ? ABAS_CURTAS[i] : nome;
    return `<button class="${page === i ? "active" : ""}" onclick="go(${i})">${rotulo}</button>`;
  }).join("");
}

function saldoLivre(cat, valor, acab, idx) {
  let s = saldo(cat, Number(valor), acab);
  vendaItens.forEach((item, i) => {
    if (i === idx || !item.chave) return;
    const [c, v] = item.chave.split("|");
    if (c !== cat || Number(v) !== Number(valor)) return;
    s -= acab === "dourado" ? Number(item.qtdDourado || 0) : Number(item.qtdPrateado || 0);
  });
  return s;
}
function avisoAcabamento(sal, qtd) {
  const teto = Math.max(sal, 0);
  if (teto <= 0 && qtd > 0) return "Estoque zerado";
  if (qtd > teto) return teto === 1 ? "Só tem 1 em estoque. Dá para vender até 1." : `Só tem ${teto} em estoque. Dá para vender até ${teto}.`;
  return "";
}
function telaVenda() {
  const bruto = brutoVenda(vendaItens);
  const desc = vendaDescFixo || taxaSobre(bruto, Math.round(vendaDescPct * 100));
  const taxa = taxaSobre(bruto, vendaTaxaBps);
  const liquido = bruto - desc - taxa;
  const itensHtml = vendaItens.map((item, idx) => {
    const [cat, valor] = (item.chave || "|").split("|");
    const salD = item.chave ? saldoLivre(cat, valor, "dourado", idx) : 0;
    const salP = item.chave ? saldoLivre(cat, valor, "prateado", idx) : 0;
    const qD = Number(item.qtdDourado || 0);
    const qP = Number(item.qtdPrateado || 0);
    const sub = cents(item.vendaUnit) * (qD + qP);
    const avisoD = item.chave ? avisoAcabamento(salD, qD) : "";
    const avisoP = item.chave ? avisoAcabamento(salP, qP) : "";
    return `<div class="card">
      <div class="line"><h3>Peça ${idx + 1}</h3><button class="link" onclick="vendaItens.splice(${idx},1); if(!vendaItens.length) vendaItens.push(novaItemVenda()); render()">remover</button></div>
      <label class="field">Peça (tipo + valor de compra)
        <select onchange="vendaItens[${idx}].chave=this.value; render()">
          <option value="">Escolher</option>
          ${pecasDisponiveis().map((p) => `<option value="${p.categoriaId}|${p.valor}" ${item.chave === p.categoriaId + "|" + p.valor ? "selected" : ""}>${nomeTipo(p.categoriaId)} · ${money(p.valor)}</option>`).join("")}
        </select>
      </label>
      <div class="pair">
        <label class="field">Qtd Dourado<input id="vd-${idx}" type="number" min="0" value="${item.qtdDourado}" oninput="vendaItens[${idx}].qtdDourado=Number(this.value)||0; syncVenda()" onchange="syncVenda()"></label>
        <label class="field">Qtd Prateado<input id="vp-${idx}" type="number" min="0" value="${item.qtdPrateado}" oninput="vendaItens[${idx}].qtdPrateado=Number(this.value)||0; syncVenda()" onchange="syncVenda()"></label>
      </div>
      <p class="muted" id="saldo-d-${idx}">${item.chave ? `Dourado: tinha ${salD} · vendendo ${qD} · Restam ${Math.max(salD - qD, 0)}` : "Escolha a peça para ver o saldo."}</p>
      <p class="muted" id="saldo-p-${idx}">${item.chave ? `Prateado: tinha ${salP} · vendendo ${qP} · Restam ${Math.max(salP - qP, 0)}` : ""}</p>
      <p class="warn" id="aviso-d-${idx}">${avisoD ? `Dourado: ${avisoD}` : ""}</p>
      <p class="warn" id="aviso-p-${idx}">${avisoP ? `Prateado: ${avisoP}` : ""}</p>
      <label class="field">Valor de venda unitário (R$)<input id="vu-${idx}" value="${item.vendaUnit}" oninput="vendaItens[${idx}].vendaUnit=this.value; syncVenda()"></label>
      <p class="muted" id="sub-${idx}">Subtotal do item: ${qD + qP} × ${money(cents(item.vendaUnit))} = ${money(sub)}</p>
    </div>`;
  }).join("");
  return `<div class="heading"><h1>Nova venda</h1><button class="link" onclick="resumoDia()">Resumo do dia</button></div>
    <section class="hero"><div class="eyebrow">Valor da venda</div><strong id="venda-bruto">${money(bruto)}</strong><small id="venda-pecas">${pecasTxt(vendaItens.reduce((s, i) => s + qtdPeca(i), 0))}</small></section>
    <label class="field">Data da venda<input id="venda-data" type="date" value="${vendaData}" onchange="vendaData=this.value"></label>
    <div class="grid"><div>${itensHtml}<p class="hint">Em cada peça, informe a quantidade de dourado e a de prateado. A mesma venda pode misturar os dois acabamentos.</p><button class="ghost" type="button" onclick="vendaItens.push(novaItemVenda()); render()">+ Adicionar peça</button></div>
    <form class="card" onsubmit="salvarVenda(event)"><h2>Fechamento</h2>
      <div class="pair">
        <label class="field">Desconto do dia (%)<input id="desc-pct" value="${vendaDescPctTexto}" oninput="aoPercentual(this.value)"></label>
        <label class="field">Taxa aplicada (%)<input id="taxa-pct" value="${vendaTaxaTexto}" oninput="aoTaxa(this.value)"></label>
      </div>
      <label class="field">Desconto fixo (R$)<input id="desc-fixo" value="${vendaDescFixoTexto}" oninput="aoFixo(this.value)"></label>
      <p class="muted" id="desc-espelho">${vendaDescPctTexto}% · ${money(vendaDescFixo)}</p>
      <label class="field">Pagamento<select onchange="setForma(this.value)">${FORMAS.map(([n]) => `<option ${n === vendaForma ? "selected" : ""}>${n}</option>`).join("")}</select></label>
      <div class="row"><span>Bruto</span><b id="fecha-bruto">${money(bruto)}</b></div>
      <div class="row"><span>Desconto</span><b id="fecha-desc">− ${money(desc)}</b></div>
      <div class="row"><span>Taxa</span><b id="fecha-taxa">− ${money(taxa)}</b></div>
      <div class="total"><span>Você recebe</span><strong id="fecha-liq">${money(liquido)}</strong></div>
      <p class="hint">Taxa sobre o valor cheio. Confira a taxa da maquininha para este pagamento.</p>
      <button class="primary">Salvar e abrir a próxima</button>
    </form></div>`;
}
function setForma(nome) {
  vendaForma = nome;
  vendaTaxaBps = (FORMAS.find((f) => f[0] === nome) || [0, 0])[1];
  vendaTaxaTexto = (vendaTaxaBps / 100).toLocaleString("pt-BR");
  render();
}
function aoPercentual(txt) {
  vendaDescPctTexto = txt;
  vendaDescPct = Number(String(txt).replace(",", ".")) || 0;
  const bruto = brutoVenda(vendaItens);
  vendaDescFixo = taxaSobre(bruto, Math.round(vendaDescPct * 100));
  vendaDescFixoTexto = vendaDescFixo ? (vendaDescFixo / 100).toLocaleString("pt-BR", { minimumFractionDigits: 2 }) : "";
  const fixo = document.getElementById("desc-fixo");
  if (fixo) fixo.value = vendaDescFixoTexto;
  syncVenda();
}
function aoFixo(txt) {
  vendaDescFixoTexto = txt;
  vendaDescFixo = cents(txt);
  const bruto = brutoVenda(vendaItens);
  const pontos = bruto === 0 ? 0 : Math.round((vendaDescFixo * 10000) / bruto) / 100;
  vendaDescPct = pontos;
  vendaDescPctTexto = String(pontos).replace(".", ",");
  const pct = document.getElementById("desc-pct");
  if (pct) pct.value = vendaDescPctTexto;
  syncVenda();
}
function aoTaxa(txt) {
  vendaTaxaTexto = txt;
  vendaTaxaBps = Math.round((Number(String(txt).replace(",", ".")) || 0) * 100);
  syncVenda();
}
function syncCompra() {
  let pecas = 0, valor = 0;
  compraLinhas.forEach((linha, idx) => {
    const qtd = Number(linha.qtdDourado || 0) + Number(linha.qtdPrateado || 0);
    const total = qtd * cents(linha.valor);
    pecas += qtd; valor += total;
    const el = document.getElementById("clin-" + idx);
    if (el) el.textContent = "Total do lote: " + qtd + " peças · " + money(total);
  });
  const t = document.getElementById("compra-total"); if (t) t.textContent = money(valor);
  const p = document.getElementById("compra-pecas"); if (p) p.textContent = pecasTxt(pecas) + " no lote";
  const p2 = document.getElementById("compra-pecas-2"); if (p2) p2.textContent = String(pecas);
  const v2 = document.getElementById("compra-valor-2"); if (v2) v2.textContent = money(valor);
}
function syncVenda() {
  const bruto = brutoVenda(vendaItens);
  const desc = vendaDescFixo || taxaSobre(bruto, Math.round(vendaDescPct * 100));
  const taxa = taxaSobre(bruto, vendaTaxaBps);
  const liquido = bruto - desc - taxa;
  const pecas = vendaItens.reduce((s, i) => s + qtdPeca(i), 0);
  const set = (id, txt) => { const el = document.getElementById(id); if (el) el.textContent = txt; };
  set("venda-bruto", money(bruto));
  set("venda-pecas", pecasTxt(pecas));
  set("fecha-bruto", money(bruto));
  set("fecha-desc", "− " + money(desc));
  set("fecha-taxa", "− " + money(taxa));
  set("fecha-liq", money(liquido));
  set("desc-espelho", `${vendaDescPctTexto}% · ${money(vendaDescFixo)}`);
  vendaItens.forEach((item, idx) => {
    const [cat, valor] = (item.chave || "|").split("|");
    const qD = Number(item.qtdDourado || 0);
    const qP = Number(item.qtdPrateado || 0);
    if (!item.chave) return;
    const salD = saldoLivre(cat, valor, "dourado", idx);
    const salP = saldoLivre(cat, valor, "prateado", idx);
    set("saldo-d-" + idx, `Dourado: tinha ${salD} · vendendo ${qD} · Restam ${Math.max(salD - qD, 0)}`);
    set("saldo-p-" + idx, `Prateado: tinha ${salP} · vendendo ${qP} · Restam ${Math.max(salP - qP, 0)}`);
    const avisoD = avisoAcabamento(salD, qD);
    const avisoP = avisoAcabamento(salP, qP);
    set("aviso-d-" + idx, avisoD ? "Dourado: " + avisoD : "");
    set("aviso-p-" + idx, avisoP ? "Prateado: " + avisoP : "");
    set("sub-" + idx, `Subtotal do item: ${qD + qP} × ${money(cents(item.vendaUnit))} = ${money(cents(item.vendaUnit) * (qD + qP))}`);
  });
}
function salvarVenda(ev) {
  ev.preventDefault();
  const itens = [];
  for (const item of vendaItens) {
    if (!item.chave) return msg("Escolha a peça em cada linha.");
    const [cat, valor] = item.chave.split("|");
    const qD = Number(item.qtdDourado || 0);
    const qP = Number(item.qtdPrateado || 0);
    const unit = cents(item.vendaUnit);
    const idx = vendaItens.indexOf(item);
    if ((qD <= 0 && qP <= 0) || unit <= 0) return msg("Confira quantidade e valor unitário.");
    for (const [acab, q] of [["dourado", qD], ["prateado", qP]]) {
      if (q <= 0) continue;
      const teto = Math.max(saldoLivre(cat, valor, acab, idx), 0);
      if (q > teto) return msg(teto <= 0 ? `${acab === "dourado" ? "Dourado" : "Prateado"}: estoque zerado` : `${acab === "dourado" ? "Dourado" : "Prateado"}: só tem ${teto} em estoque. Dá para vender até ${teto}.`);
      itens.push({ categoriaId: cat, valorCompraUnitarioCentavos: Number(valor), acabamento: acab, quantidade: q, valorVendaUnitarioCentavos: unit });
    }
  }
  const bruto = itens.reduce((s, i) => s + i.valorVendaUnitarioCentavos * i.quantidade, 0);
  const desc = vendaDescFixo || taxaSobre(bruto, Math.round(vendaDescPct * 100));
  if (bruto - desc - taxaSobre(bruto, vendaTaxaBps) < 0) return msg("Confira as peças, o valor e os descontos.");
  if (!vendaData) return msg("Informe a data da venda.");
  vendas.push({ id: "v" + Date.now(), data: vendaData, forma: vendaForma, taxaBps: vendaTaxaBps, descontoCentavos: desc, cancelada: false, motivoCancelamento: "", itens });
  vendaItens = [novaItemVenda()];
  vendaData = HOJE;
  vendaDescPct = 0; vendaDescPctTexto = "0"; vendaDescFixo = 0; vendaDescFixoTexto = ""; vendaForma = "Crédito à vista"; vendaTaxaBps = 336; vendaTaxaTexto = "3,36";
  render();
  msg("Venda salva. Próxima venda aberta.");
}

function telaCompra() {
  const linhas = compraLinhas.map((linha, idx) => {
    const qtd = Number(linha.qtdDourado || 0) + Number(linha.qtdPrateado || 0);
    const total = qtd * cents(linha.valor);
    const achados = tipos.filter((t) => t.nome.toLowerCase().includes((linha.busca || "").toLowerCase()));
    return `<div class="card">
      <div class="line"><h3>Lote ${idx + 1}</h3><button class="link" type="button" onclick="compraLinhas.splice(${idx},1); if(!compraLinhas.length) compraLinhas.push(novaLinhaCompra()); render()">remover</button></div>
      <label class="field busca">Tipo de peça (seletor com busca)
        <input id="busca-${idx}" value="${linha.busca}" placeholder="Buscar tipo cadastrado" oninput="compraLinhas[${idx}].busca=this.value; compraLinhas[${idx}].aberto=true; render()">
        ${linha.aberto ? `<div class="lista-busca">${achados.map((t) => `<button type="button" onclick="compraLinhas[${idx}].categoriaId='${t.id}'; compraLinhas[${idx}].busca='${t.nome}'; compraLinhas[${idx}].aberto=false; render()">${t.nome}</button>`).join("") || `<button type="button" onclick="criarTipo(${idx})">Criar “${linha.busca}”</button>`}</div>` : ""}
      </label>
      <label class="field">Valor unitário de compra (R$)<input id="cvalor-${idx}" value="${linha.valor}" oninput="compraLinhas[${idx}].valor=this.value; render()"></label>
      <div class="pair">
        <label class="field">Qtd Dourado<input id="cd-${idx}" type="number" min="0" value="${linha.qtdDourado}" oninput="compraLinhas[${idx}].qtdDourado=Number(this.value)||0; syncCompra()" onchange="syncCompra()"></label>
        <label class="field">Qtd Prateado<input id="cp-${idx}" type="number" min="0" value="${linha.qtdPrateado}" oninput="compraLinhas[${idx}].qtdPrateado=Number(this.value)||0; syncCompra()" onchange="syncCompra()"></label>
      </div>
      <p class="muted" id="clin-${idx}">Total do lote: ${qtd} peças · ${money(total)}</p>
    </div>`;
  }).join("");
  const pecas = compraLinhas.reduce((s, l) => s + Number(l.qtdDourado || 0) + Number(l.qtdPrateado || 0), 0);
  const valor = compraLinhas.reduce((s, l) => s + (Number(l.qtdDourado || 0) + Number(l.qtdPrateado || 0)) * cents(l.valor), 0);
  return `<div class="heading"><h1>Compra do lote</h1></div>
    <section class="hero"><div class="eyebrow">Total investido</div><strong id="compra-total">${money(valor)}</strong><small id="compra-pecas">${pecasTxt(pecas)} no lote</small></section>
    <form onsubmit="salvarCompra(event)">
      <label class="field">Data da compra<input type="date" value="${compraData}" onchange="compraData=this.value"></label>
      ${linhas}
      <button class="ghost" type="button" onclick="compraLinhas.push(novaLinhaCompra()); render()">+ Adicionar lote</button>
      <div class="row"><span>Total de peças</span><b id="compra-pecas-2">${pecas}</b></div>
      <div class="row"><span>Valor total da compra</span><b id="compra-valor-2">${money(valor)}</b></div>
      <p class="hint">Compra editável e excluível depois, sem bloqueio. Tipo novo só nasce se a busca não encontrar.</p>
      <button class="primary">Salvar compra</button>
    </form>`;
}
function criarTipo(idx) {
  const nome = (compraLinhas[idx].busca || "").trim();
  if (!nome) return;
  const id = nome.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-");
  if (!tipos.some((t) => t.id === id)) tipos.push({ id, nome });
  compraLinhas[idx].categoriaId = id;
  compraLinhas[idx].busca = nome;
  compraLinhas[idx].aberto = false;
  render();
}
function salvarCompra(ev) {
  ev.preventDefault();
  const linhas = [];
  for (const linha of compraLinhas) {
    const qtd = Number(linha.qtdDourado || 0) + Number(linha.qtdPrateado || 0);
    if (!linha.categoriaId || cents(linha.valor) <= 0 || qtd <= 0) return msg("Preencha tipo, valor unitário e quantidades em cada lote.");
    linhas.push({ categoriaId: linha.categoriaId, valorUnitarioCentavos: cents(linha.valor), qtdDourado: Number(linha.qtdDourado || 0), qtdPrateado: Number(linha.qtdPrateado || 0) });
  }
  compras.push({ id: "c" + Date.now(), data: compraData, linhas });
  compraLinhas = [novaLinhaCompra()];
  render();
  msg("Compra registrada.");
}

function movimentoGrupo(cat, valor) {
  const acc = { vd: 0, vp: 0, cd: 0, cp: 0, valorCompras: 0 };
  for (const compra of compras) {
    if (!noIntervalo(compra.data, movDe, movAte)) continue;
    for (const linha of compra.linhas) {
      if (linha.categoriaId !== cat || linha.valorUnitarioCentavos !== valor) continue;
      acc.cd += linha.qtdDourado; acc.cp += linha.qtdPrateado;
      acc.valorCompras += (linha.qtdDourado + linha.qtdPrateado) * linha.valorUnitarioCentavos;
    }
  }
  for (const venda of vendasAtivas()) {
    if (!noIntervalo(venda.data, movDe, movAte)) continue;
    for (const item of venda.itens) {
      if (item.categoriaId !== cat || item.valorCompraUnitarioCentavos !== valor) continue;
      if (item.acabamento === "dourado") acc.vd += item.quantidade; else acc.vp += item.quantidade;
    }
  }
  return acc;
}
function telaMovimento() {
  const grupos = pecasDisponiveis().filter((g) => filtroTipo === "todos" || g.categoriaId === filtroTipo);
  const chips = tipos.map((t) => {
    const n = pecasDisponiveis().filter((g) => g.categoriaId === t.id).length;
    return n ? `<button class="${filtroTipo === t.id ? "on" : ""}" onclick="filtroTipo='${t.id}'; render()">${t.nome} (${n})</button>` : "";
  }).join("");
  const cards = grupos.map((g) => {
    const m = movimentoGrupo(g.categoriaId, g.valor);
    const sd = saldoAte(g.categoriaId, g.valor, "dourado", movAte);
    const sp = saldoAte(g.categoriaId, g.valor, "prateado", movAte);
    const hd = saldo(g.categoriaId, g.valor, "dourado");
    const hp = saldo(g.categoriaId, g.valor, "prateado");
    const vendasN = m.vd + m.vp, comprasN = m.cd + m.cp;
    const pouca = comprasN > 0 && vendasN * 5 < comprasN;
    const chave = g.categoriaId + "|" + g.valor;
    const aberto = !gruposFechados.has(chave);
    const subAberto = `${vendasN} vendidas · ${comprasN} compradas`;
    const subFechado = `${subAberto} · Saldo hoje: ${hd + hp}`;
    return `<details data-grupo="${chave}" ${aberto ? "open" : ""} ontoggle="marcarGrupo('${chave}', this.open)"><summary><div class="ident">${iconeTipo(g.categoriaId)}<div><h3>${nomeTipo(g.categoriaId)} · ${money(g.valor)}</h3><small data-aberto="${subAberto}" data-fechado="${subFechado}">${aberto ? subAberto : subFechado}</small></div></div><span class="sinal" aria-hidden="true">${aberto ? "−" : "+"}</span></summary>
      <table><thead><tr><th>Movimento</th><th>Dour.</th><th>Prat.</th><th>Total</th></tr></thead><tbody>
        <tr><td>Vendas</td><td>${m.vd}</td><td>${m.vp}</td><td>${vendasN}</td></tr>
        <tr><td>Compras</td><td>${m.cd}</td><td>${m.cp}</td><td>${comprasN}</td></tr>
        <tr><td>Saldo final</td><td class="${sd < 0 ? "neg" : ""}">${sd}</td><td class="${sp < 0 ? "neg" : ""}">${sp}</td><td>${sd + sp}</td></tr>
        <tr><td>Saldo hoje</td><td class="${hd < 0 ? "neg" : ""}">${hd}</td><td class="${hp < 0 ? "neg" : ""}">${hp}</td><td>${hd + hp}</td></tr>
      </tbody></table>
      <div class="row"><span>Valor das compras</span><b>${money(m.valorCompras)}</b></div>
      ${pouca ? `<div class="faixa-alerta" role="status"><span aria-hidden="true">⚠</span> Pouca saída neste período</div>` : ""}
    </details>`;
  }).join("");
  const lista = editandoLista ? `<div class="card"><h2>Editar lista</h2>${tipos.map((t) => `<div class="row"><input class="nome-tipo" value="${t.nome}" onchange="renomearTipo('${t.id}', this.value)"><button class="link" onclick="apagarTipo('${t.id}')">Apagar</button></div>`).join("")}
    <label class="field">Novo tipo<input id="novoTipo"></label><button class="ghost" type="button" onclick="acrescentarTipo()">Acrescentar</button></div>` : "";
  return `<div class="heading"><h1>Movimentação</h1><button class="link" onclick="editandoLista=!editandoLista; render()">Editar lista</button></div>
    ${lista}
    ${cartaoIntervalo("mov", movDe, movAte, movAvisoDatas)}
    <p class="muted">Ir para o tipo</p>
    <div class="pills"><button class="${filtroTipo === "todos" ? "on" : ""}" onclick="filtroTipo='todos'; render()">Todos</button>${chips}</div>
    <div class="card"><h2>Movimento das peças</h2>${cards || "<p class='muted'>Nenhum grupo neste filtro.</p>"}</div>`;
}
function marcarGrupo(chave, aberto) {
  if (aberto) gruposFechados.delete(chave);
  else gruposFechados.add(chave);
  const card = document.querySelector(`[data-grupo="${chave}"]`);
  if (!card) return;
  const sinal = card.querySelector(".sinal");
  if (sinal) sinal.textContent = aberto ? "−" : "+";
  const sub = card.querySelector("small");
  if (sub) sub.textContent = aberto ? sub.dataset.aberto : sub.dataset.fechado;
}
function saldoAte(cat, valor, acab, ate) {
  let s = 0;
  for (const compra of compras) {
    if (compra.data > ate) continue;
    for (const linha of compra.linhas) {
      if (linha.categoriaId === cat && linha.valorUnitarioCentavos === valor) s += acab === "dourado" ? linha.qtdDourado : linha.qtdPrateado;
    }
  }
  for (const venda of vendasAtivas()) {
    if (venda.data > ate) continue;
    for (const item of venda.itens) {
      if (item.categoriaId === cat && item.valorCompraUnitarioCentavos === valor && item.acabamento === acab) s -= item.quantidade;
    }
  }
  return s;
}
function aplicarDatas(tela, de, ate) {
  if (!de || !ate) return;
  if (de > ate) {
    if (tela === "lucro") lucroAvisoDatas = "Confira a ordem das datas.";
    else movAvisoDatas = "Confira a ordem das datas.";
    render();
    return;
  }
  if (tela === "lucro") { lucroDe = de; lucroAte = ate; lucroAvisoDatas = ""; }
  else { movDe = de; movAte = ate; movAvisoDatas = ""; }
  render();
}
function preset(tela, i) {
  const de = i === 1 ? "2026-12-16" : "2026-12-01";
  const ate = i === 0 ? "2026-12-15" : "2026-12-31";
  aplicarDatas(tela, de, ate);
}
function renomearTipo(id, nome) { const t = tipos.find((x) => x.id === id); if (t) t.nome = nome; }
function apagarTipo(id) {
  const usado = compras.some((c) => c.linhas.some((l) => l.categoriaId === id)) || vendas.some((v) => v.itens.some((i) => i.categoriaId === id));
  if (usado) return msg("Tipo com lançamento não se apaga.");
  tipos = tipos.filter((t) => t.id !== id);
  render();
}
function acrescentarTipo() {
  const nome = (document.querySelector("#novoTipo") || {}).value || "";
  if (!nome.trim()) return;
  const id = nome.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, "-");
  if (!tipos.some((t) => t.id === id)) tipos.push({ id, nome: nome.trim() });
  render();
}

function telaLucro() {
  const vs = vendasAtivas().filter((v) => noIntervalo(v.data, lucroDe, lucroAte));
  const liquidas = vs.reduce((s, v) => s + liquidoDe(v).liquido, 0);
  const comprasP = compras.filter((c) => noIntervalo(c.data, lucroDe, lucroAte)).reduce((s, c) => s + c.linhas.reduce((a, l) => a + (l.qtdDourado + l.qtdPrateado) * l.valorUnitarioCentavos, 0), 0);
  const custosP = custos.filter((c) => noIntervalo(c.data, lucroDe, lucroAte)).reduce((s, c) => s + c.valorCentavos, 0);
  const custoPecas = vs.reduce((s, v) => s + v.itens.reduce((a, i) => a + i.valorCompraUnitarioCentavos * i.quantidade, 0), 0);
  const caixa = liquidas - comprasP - custosP;
  const real = liquidas - custoPecas - custosP;
  const dist = real > 0 ? {
    investir: Math.round(real * reparticao.investir / 100),
    reservar: Math.round(real * reparticao.reservar / 100),
  } : { investir: 0, reservar: 0 };
  dist.retirar = real > 0 ? real - dist.investir - dist.reservar : 0;
  const lista = [
    ...vendas.filter((v) => noIntervalo(v.data, lucroDe, lucroAte)).map((v) => ({ tipo: "venda", data: v.data, id: v.id, txt: `${dataBr(v.data)} · venda · ${money(liquidoDe(v).liquido)}${v.cancelada ? " · cancelada · " + v.motivoCancelamento : ""}`, cancelada: v.cancelada })),
    ...compras.filter((c) => noIntervalo(c.data, lucroDe, lucroAte)).map((c) => ({ tipo: "compra", data: c.data, id: c.id, txt: `${dataBr(c.data)} · compra` })),
    ...custos.filter((c) => noIntervalo(c.data, lucroDe, lucroAte)).map((c) => ({ tipo: "custo", data: c.data, id: c.id, txt: `${dataBr(c.data)} · custo · ${money(c.valorCentavos)}` })),
  ].sort((a, b) => a.data.localeCompare(b.data) || a.tipo.localeCompare(b.tipo));
  const barra = real > 0 ? `<div class="barra" aria-hidden="true">${reparticao.investir ? `<i class="inv" style="flex:${reparticao.investir}"></i>` : ""}${reparticao.reservar ? `<i class="res" style="flex:${reparticao.reservar}"></i>` : ""}${reparticao.retirar ? `<i class="ret" style="flex:${reparticao.retirar}"></i>` : ""}</div>` : "";
  return `<div class="heading"><h1>Lucro por período</h1></div>
    <section class="hero"><div class="eyebrow">Lucro do período</div><strong>${moneySinal(real)}</strong><small>${dataBr(lucroDe)} a ${dataBr(lucroAte)}</small></section>
    ${cartaoIntervalo("lucro", lucroDe, lucroAte, lucroAvisoDatas)}
    <div class="card"><h2>Fluxo de caixa</h2>
      <div class="row"><span>Vendas líquidas</span><b>${money(liquidas)}</b></div>
      <div class="row"><span>Compras do período</span><b>− ${money(comprasP)}</b></div>
      <div class="row"><span>Custos do período</span><b>− ${money(custosP)}</b></div>
      <div class="total"><span>Caixa</span><strong class="${caixa < 0 ? "neg" : ""}">${moneySinal(caixa)}</strong></div>
    </div>
    <div class="card"><h2>Lucro real por venda</h2>
      <div class="row"><span>Vendas líquidas</span><b>${money(liquidas)}</b></div>
      <div class="row"><span>Custo das peças vendidas</span><b>− ${money(custoPecas)}</b></div>
      <div class="row"><span>Custos do negócio (frete, embalagem etc.)</span><b>− ${money(custosP)}</b></div>
      <div class="total"><span>Lucro real</span><strong class="${real < 0 ? "neg" : ""}">${moneySinal(real)}</strong></div>
      <p class="hint">Investir, reservar e tirar usam o lucro real. Esse número não é o dinheiro que sobrou depois de pagar o lote.</p>
    </div>
    <div class="card"><h2>Distribuição do lucro</h2>
      <p class="muted">Percentuais definidos para o lucro</p>
      ${barra}
      <div class="row"><span>Investir</span><b>${money(dist.investir)}</b></div>
      <div class="row"><span>Reservar</span><b>${money(dist.reservar)}</b></div>
      <div class="row"><span>Retirar</span><b>${money(dist.retirar)}</b></div>
      ${real <= 0 ? `<p class="hint">Sem lucro disponível para distribuir.</p>` : ""}
      <label class="field">Investir<input id="rep-investir" value="${reparticaoTexto.investir}" oninput="reparticaoTexto.investir=this.value"></label>
      <label class="field">Reservar<input id="rep-reservar" value="${reparticaoTexto.reservar}" oninput="reparticaoTexto.reservar=this.value"></label>
      <label class="field">Retirar<input id="rep-retirar" value="${reparticaoTexto.retirar}" oninput="reparticaoTexto.retirar=this.value"></label>
      <button class="primary" type="button" onclick="gravarReparticao()">Gravar</button>
      ${avisoReparticao ? `<p class="warn">${avisoReparticao}</p>` : ""}
    </div>
    <div class="card"><h2>Lançamentos do período</h2>${lista.map((l) => `<div class="row ${l.cancelada ? "cancelada" : ""}"><span>${l.txt}</span><span class="acoes">${acoesLista(l)}</span></div>`).join("")}</div>`;
}
function gravarReparticao() {
  const investir = Number(String(reparticaoTexto.investir).trim());
  const reservar = Number(String(reparticaoTexto.reservar).trim());
  const retirar = Number(String(reparticaoTexto.retirar).trim());
  if (![investir, reservar, retirar].every((n) => Number.isInteger(n))) {
    avisoReparticao = "Os três percentuais precisam somar 100.";
    render();
    return;
  }
  if (investir + reservar + retirar !== 100) {
    avisoReparticao = "Os três percentuais precisam somar 100.";
    render();
    return;
  }
  reparticao = { investir, reservar, retirar };
  avisoReparticao = "";
  render();
}
function acoesLista(l) {
  if (l.tipo === "venda" && l.cancelada) return `<button onclick="apagarLanc('venda','${l.id}')">Apagar</button>`;
  if (l.tipo === "venda") return `<button onclick="msg('Correção abre a venda. Neste protótipo, use Cancelar ou lance de novo.')">Corrigir</button><button onclick="pedirCancelar('${l.id}')">Cancelar</button><button onclick="apagarLanc('venda','${l.id}')">Apagar</button>`;
  return `<button onclick="msg('Correção de ${l.tipo} entra no fluxo da tela correspondente.')">Corrigir</button><button onclick="apagarLanc('${l.tipo}','${l.id}')">Apagar</button>`;
}
function pedirCancelar(id) {
  inside.innerHTML = `<h2>Cancelar venda</h2><label class="field">Motivo e observação<textarea id="motivo" rows="3"></textarea></label><button class="primary" onclick="confirmarCancelar('${id}')">Confirmar cancelamento</button><button class="ghost" type="button" onclick="resumoDia()">Voltar ao resumo</button>`;
  dlg.showModal();
}
function confirmarCancelar(id) {
  const motivo = (document.querySelector("#motivo") || {}).value || "";
  if (!motivo.trim()) return msg("Informe o motivo e a observação.");
  const v = vendas.find((x) => x.id === id);
  if (!v || v.cancelada) return;
  v.cancelada = true;
  v.motivoCancelamento = motivo.trim();
  dlg.close();
  render();
  msg("Venda cancelada.");
}
function apagarLanc(tipo, id) {
  if (!confirm("Apagar este lançamento? Não tem como desfazer.")) return;
  if (tipo === "venda") vendas = vendas.filter((v) => v.id !== id);
  if (tipo === "compra") compras = compras.filter((c) => c.id !== id);
  if (tipo === "custo") custos = custos.filter((c) => c.id !== id);
  render();
}
function resumoDia() {
  const doDia = vendas.filter((v) => v.data === HOJE);
  const ativas = doDia.filter((v) => !v.cancelada);
  const pecas = ativas.reduce((s, v) => s + v.itens.reduce((a, i) => a + i.quantidade, 0), 0);
  const liquidas = ativas.reduce((s, v) => s + liquidoDe(v).liquido, 0);
  inside.innerHTML = `<h2>Resumo do dia</h2>
    <div class="row"><span>Vendas registradas</span><b>${ativas.length}</b></div>
    <div class="row"><span>Peças vendidas</span><b>${pecas}</b></div>
    <div class="row"><span>Vendas líquidas</span><b>${money(liquidas)}</b></div>`
    + (doDia.map((v) => `<div class="row ${v.cancelada ? "cancelada" : ""}"><span>${dataBr(v.data)} · ${money(liquidoDe(v).liquido)}${v.cancelada ? " · cancelada · " + v.motivoCancelamento : ""}</span><span class="acoes">${acoesLista({ tipo: "venda", id: v.id, cancelada: v.cancelada })}</span></div>`).join("") || "<p>Nenhuma venda hoje.</p>")
    + `<button class="ghost" type="button" onclick="dlg.close()">Fechar</button>`;
  dlg.showModal();
}

function telaCusto() {
  const lista = editandoCusto ? `${tiposCusto.map((t) => `<div class="row"><input class="nome-tipo" value="${t}" onchange="renomearTipoCusto('${t}', this.value)"><button class="link" type="button" onclick="apagarTipoCusto('${t}')">Apagar</button></div>`).join("")}
    <label class="field">Novo tipo<input id="novoTipoCusto"></label><button class="ghost" type="button" onclick="acrescentarTipoCusto()">Acrescentar</button>` : "";
  return `<div class="heading"><h1>Novo custo</h1></div>
    <section class="hero"><div class="eyebrow">Valor da despesa</div><strong>${money(custoValor)}</strong><small>${custoTipo}</small></section>
    <form class="grid" onsubmit="salvarCusto(event)">
      <section class="card"><div class="line"><h2>Tipo de despesa</h2><button class="link" type="button" onclick="editandoCusto=!editandoCusto; render()">Editar lista</button></div>
        <div class="pills">${tiposCusto.map((t) => `<button type="button" class="${t === custoTipo ? "on" : ""}" onclick="custoTipo='${t}'; render()">${t}</button>`).join("")}</div>
        ${lista}
      </section>
      <section class="card"><h2>Lançamento</h2>
        <label class="field">Data da despesa<input type="date" value="${custoData}" onchange="custoData=this.value"></label>
        <label class="field">Valor (R$)<input id="custo-valor" value="${custoTexto}" oninput="custoTexto=this.value; custoValor=cents(this.value); render()"></label>
        <p class="hint">O valor integral entra na quinzena desta data.</p>
        <button class="primary">Salvar custo</button>
      </section>
    </form>`;
}
function renomearTipoCusto(atual, nome) {
  const novo = String(nome || "").trim();
  if (!novo) return;
  tiposCusto = tiposCusto.map((t) => t === atual ? novo : t);
  if (custoTipo === atual) custoTipo = novo;
  custos.forEach((c) => { if (c.tipo === atual) c.tipo = novo; });
  render();
}
function apagarTipoCusto(nome) {
  if (custos.some((c) => c.tipo === nome)) return msg("Tipo com lançamento não se apaga.");
  tiposCusto = tiposCusto.filter((t) => t !== nome);
  if (custoTipo === nome) custoTipo = "";
  render();
}
function acrescentarTipoCusto() {
  const nome = ((document.querySelector("#novoTipoCusto") || {}).value || "").trim();
  if (!nome) return;
  if (!tiposCusto.includes(nome)) tiposCusto.push(nome);
  render();
}
function salvarCusto(ev) {
  ev.preventDefault();
  if (!custoTipo || custoValor <= 0) return msg("Informe o valor da despesa.");
  custos.push({ id: "k" + Date.now(), data: custoData, tipo: custoTipo, valorCentavos: custoValor });
  custoTipo = "";
  custoValor = 0;
  custoTexto = "";
  custoData = HOJE;
  render();
  msg("Custo registrado.");
}

function render() {
  const ativo = document.activeElement;
  const focoId = ativo && ativo.id;
  const ini = ativo && typeof ativo.selectionStart === "number" ? ativo.selectionStart : null;
  const fim = ativo && typeof ativo.selectionEnd === "number" ? ativo.selectionEnd : null;
  document.querySelector("#hoje").textContent = "23 dez 2026";
  renderNav();
  main.innerHTML = [telaVenda, telaLucro, telaMovimento, telaCompra, telaCusto][page]();
  if (focoId) {
    const el = document.getElementById(focoId);
    if (el) {
      el.focus();
      if (el.type !== "number" && ini !== null && el.setSelectionRange) {
        try { el.setSelectionRange(ini, fim); } catch (_) {}
      }
    }
  }
}
window.addEventListener("resize", renderNav);
render();
