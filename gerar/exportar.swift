// Exporta a assinatura da Monowei, MONOWEI 物為, em vetor (SVG e PDF) e em PNG transparente,
// com as mesmas medidas da assinatura do app Tianming (GeometriaDaMarca, em Assinatura.swift).
// Os ideogramas saem na Noto Sans SC Light (OFL, livre para virar logo), na mesma altura de tinta
// que a PingFang SC Light teria. Uso: exportar <pasta> <Outfit-Light.otf> <NotoSansSC-VF.ttf> [<pasta-da-comparação>]
import AppKit
import CoreText
import SwiftUI

@main
struct Exportar {
    /// Respiro em volta da tinta, em corpo do MONOWEI (metade da altura das maiúsculas, mais ou menos).
    static let respiro: CGFloat = 0.36
    /// Escala do SVG e do PDF: 1 corpo = 100 unidades (pontos no PDF).
    static let escala: CGFloat = 100
    /// A instância Light da Noto Sans SC variável (o CoreText a chama assim).
    static let notoLight = "NotoSansSC-Thin_Light"
    static let cores: [(nome: String, cor: CGColor, hex: String)] = [
        ("preto", CGColor(srgbRed: 0x0b / 255, green: 0x0a / 255, blue: 0x0c / 255, alpha: 1), "#0b0a0c"),
        ("branco", CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1), "#ffffff"),
    ]

    static func main() throws {
        let argumentos = CommandLine.arguments
        guard argumentos.count >= 4 else {
            FileHandle.standardError.write(Data("uso: exportar <pasta> <Outfit-Light.otf> <NotoSansSC-VF.ttf> [<comparação>]\n".utf8))
            exit(2)
        }
        let saida = URL(fileURLWithPath: argumentos[1], isDirectory: true)
        guard registrarFonte(url: URL(fileURLWithPath: argumentos[2])),
              registrarFonte(url: URL(fileURLWithPath: argumentos[3])) else {
            FileHandle.standardError.write(Data("não registrou as fontes\n".utf8)); exit(1)
        }
        try FileManager.default.createDirectory(at: saida, withIntermediateDirectories: true)

        // A PingFang define a altura (foi a escolhida no olho); a Noto é escalada para a mesma tinta.
        let ideogramas = "物為"
        let base = IdeogramasDaMarca.pingFangLight
        let pingFang = GeometriaDaMarca(ideogramas: ideogramas, fonte: base.nomePostScript, corpo: base.corpo, espaco: base.espaco)
        let notoNoCorpo = GeometriaDaMarca(ideogramas: ideogramas, fonte: notoLight, corpo: base.corpo, espaco: base.espaco)
        let corpoDaNoto = base.corpo * pingFang.marca.tamanho.height / notoNoCorpo.marca.tamanho.height
        let noto = GeometriaDaMarca(ideogramas: ideogramas, fonte: notoLight, corpo: corpoDaNoto, espaco: base.espaco)
        print("corpo da Noto: \(n(corpoDaNoto)) (PingFang \(n(base.corpo)))")
        if argumentos.count >= 5 {
            let comparacao = URL(fileURLWithPath: argumentos[4], isDirectory: true)
            try FileManager.default.createDirectory(at: comparacao, withIntermediateDirectories: true)
            for (nome, g) in [("pingfang", pingFang), ("noto", noto)] {
                let p = g.assinatura
                var t = CGAffineTransform(a: escala, b: 0, c: 0, d: escala, tx: respiro * escala, ty: respiro * escala)
                guard let c = p.caminho.cgPath.copy(using: &t) else { continue }
                try png(c, largura: (p.tamanho.width + 2 * respiro) * escala, altura: (p.tamanho.height + 2 * respiro) * escala,
                        cor: cores[0].cor, larguraEmPx: 2000, para: comparacao.appendingPathComponent("\(nome).png"))
            }
        }

        let peca = noto.assinatura
        let r = respiro
        // Contorno em unidades de saída, com o respiro, y para baixo (como no SVG).
        var t = CGAffineTransform(a: escala, b: 0, c: 0, d: escala, tx: r * escala, ty: r * escala)
        guard let caminho = peca.caminho.cgPath.copy(using: &t) else { exit(1) }
        let largura = (peca.tamanho.width + 2 * r) * escala
        let altura = (peca.tamanho.height + 2 * r) * escala
        let d = svgPath(caminho)

        for (nome, cor, hex) in cores {
            let base = "monowei-assinatura-\(nome)"
            let svg = """
            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 \(n(largura)) \(n(altura))" width="\(n(largura))" height="\(n(altura))" role="img" aria-label="MONOWEI 物為">
            <title>MONOWEI 物為</title>
            <path fill="\(hex)" fill-rule="nonzero" d="\(d)"/>
            </svg>

            """
            try svg.write(to: saida.appendingPathComponent("\(base).svg"), atomically: true, encoding: .utf8)
            try pdf(caminho, largura: largura, altura: altura, cor: cor, para: saida.appendingPathComponent("\(base).pdf"))
            for px in [2000, 4000] {
                try png(caminho, largura: largura, altura: altura, cor: cor, larguraEmPx: px,
                        para: saida.appendingPathComponent("\(base)-\(px)px.png"))
            }
        }
        // Versão que herda a cor do texto, para quem for usar o SVG embutido numa página.
        let corrente = """
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 \(n(largura)) \(n(altura))" role="img" aria-label="MONOWEI 物為">
        <title>MONOWEI 物為</title>
        <path fill="currentColor" d="\(d)"/>
        </svg>

        """
        try corrente.write(to: saida.appendingPathComponent("monowei-assinatura-cor-do-texto.svg"), atomically: true, encoding: .utf8)
        print("ok \(n(largura))×\(n(altura))")
    }

    static func n(_ v: CGFloat) -> String {
        let s = String(format: "%.2f", v)
        return s.contains(".") ? s.replacingOccurrences(of: #"\.?0+$"#, with: "", options: .regularExpression) : s
    }

    static func svgPath(_ p: CGPath) -> String {
        var partes: [String] = []
        p.applyWithBlock { el in
            let e = el.pointee
            let pt = e.points
            switch e.type {
            case .moveToPoint: partes.append("M\(n(pt[0].x)) \(n(pt[0].y))")
            case .addLineToPoint: partes.append("L\(n(pt[0].x)) \(n(pt[0].y))")
            case .addQuadCurveToPoint: partes.append("Q\(n(pt[0].x)) \(n(pt[0].y)) \(n(pt[1].x)) \(n(pt[1].y))")
            case .addCurveToPoint: partes.append("C\(n(pt[0].x)) \(n(pt[0].y)) \(n(pt[1].x)) \(n(pt[1].y)) \(n(pt[2].x)) \(n(pt[2].y))")
            case .closeSubpath: partes.append("Z")
            @unknown default: break
            }
        }
        return partes.joined()
    }

    /// No PDF o y cresce para cima: vira o contorno antes de pintar.
    static func pdf(_ p: CGPath, largura: CGFloat, altura: CGFloat, cor: CGColor, para url: URL) throws {
        var caixa = CGRect(x: 0, y: 0, width: largura, height: altura)
        let info = [kCGPDFContextTitle as String: "MONOWEI 物為", kCGPDFContextCreator as String: "Monowei"] as CFDictionary
        guard let ctx = CGContext(url as CFURL, mediaBox: &caixa, info) else { throw CocoaError(.fileWriteUnknown) }
        ctx.beginPDFPage(nil)
        ctx.translateBy(x: 0, y: altura)
        ctx.scaleBy(x: 1, y: -1)
        ctx.addPath(p)
        ctx.setFillColor(cor)
        ctx.fillPath()
        ctx.endPDFPage()
        ctx.closePDF()
    }

    static func png(_ p: CGPath, largura: CGFloat, altura: CGFloat, cor: CGColor, larguraEmPx: Int, para url: URL) throws {
        let k = CGFloat(larguraEmPx) / largura
        let w = larguraEmPx, h = Int((altura * k).rounded())
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { throw CocoaError(.fileWriteUnknown) }
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: k, y: -k)
        ctx.addPath(p)
        ctx.setFillColor(cor)
        ctx.setShouldAntialias(true)
        ctx.fillPath()
        guard let imagem = ctx.makeImage(),
              let destino = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil) else { throw CocoaError(.fileWriteUnknown) }
        CGImageDestinationAddImage(destino, imagem, nil)
        guard CGImageDestinationFinalize(destino) else { throw CocoaError(.fileWriteUnknown) }
    }
}
