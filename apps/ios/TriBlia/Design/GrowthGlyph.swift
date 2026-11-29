import SwiftUI

/// El dibujo de cada nivel: la misma planta en cuatro etapas. Semilla en la
/// tierra, brote con raíces, tronco con ramas y árbol con fruto. Se dibuja
/// con trazos para que escale limpio de 28 a 140 puntos.
struct GrowthGlyph: View {
    let level: String
    var color: Color = .white

    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height)
            let w = s / 100
            ctx.translateBy(x: (size.width - s) / 2, y: (size.height - s) / 2)
            let line = StrokeStyle(lineWidth: 6 * w, lineCap: .round, lineJoin: .round)
            let thin = StrokeStyle(lineWidth: 4 * w, lineCap: .round, lineJoin: .round)
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * w) }
            func stroke(_ path: Path, _ style: StrokeStyle = line) { ctx.stroke(path, with: .color(color), style: style) }
            func fill(_ path: Path) { ctx.fill(path, with: .color(color)) }
            func leaf(from a: CGPoint, to b: CGPoint, bulge: CGFloat) -> Path {
                Path { pa in
                    let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
                    let dx = b.x - a.x, dy = b.y - a.y
                    let n = CGPoint(x: -dy * bulge, y: dx * bulge)
                    pa.move(to: a)
                    pa.addQuadCurve(to: b, control: CGPoint(x: mid.x + n.x, y: mid.y + n.y))
                    pa.addQuadCurve(to: a, control: CGPoint(x: mid.x - n.x, y: mid.y - n.y))
                }
            }

            let ground: CGFloat = level == "semilla" ? 70 : 66
            // La tierra: un arco suave. Donde la planta la atraviesa se abre,
            // porque una línea entera cruzando el tallo parecería una cruz.
            stroke(Path { pa in
                if level == "semilla" {
                    pa.move(to: p(12, ground + 6))
                    pa.addQuadCurve(to: p(88, ground + 6), control: p(50, ground - 4))
                } else {
                    pa.move(to: p(12, ground + 6))
                    pa.addQuadCurve(to: p(40, ground), control: p(25, ground + 1))
                    pa.move(to: p(60, ground))
                    pa.addQuadCurve(to: p(88, ground + 6), control: p(75, ground + 1))
                }
            })

            switch level {
            case "raiz":
                stroke(Path { $0.move(to: p(50, ground)); $0.addLine(to: p(50, 36)) })
                fill(leaf(from: p(50, 44), to: p(30, 30), bulge: 0.35))
                fill(leaf(from: p(50, 40), to: p(70, 24), bulge: 0.35))
                stroke(Path { pa in
                    pa.move(to: p(50, ground + 2)); pa.addQuadCurve(to: p(36, 92), control: p(48, 84))
                    pa.move(to: p(50, ground + 2)); pa.addQuadCurve(to: p(64, 94), control: p(52, 86))
                    pa.move(to: p(50, ground + 2)); pa.addLine(to: p(50, 90))
                }, thin)
            case "tronco":
                fill(Path { pa in
                    pa.move(to: p(43, ground)); pa.addLine(to: p(46, 30)); pa.addLine(to: p(54, 30)); pa.addLine(to: p(57, ground)); pa.closeSubpath()
                })
                stroke(Path { pa in
                    pa.move(to: p(48, 46)); pa.addQuadCurve(to: p(28, 30), control: p(36, 44))
                    pa.move(to: p(52, 40)); pa.addQuadCurve(to: p(72, 24), control: p(64, 38))
                }, thin)
                fill(leaf(from: p(28, 30), to: p(18, 18), bulge: 0.4))
                fill(leaf(from: p(72, 24), to: p(84, 14), bulge: 0.4))
                fill(leaf(from: p(50, 30), to: p(50, 12), bulge: 0.4))
            case "fruto":
                fill(Path { pa in
                    pa.move(to: p(44, ground)); pa.addLine(to: p(46, 44)); pa.addLine(to: p(54, 44)); pa.addLine(to: p(56, ground)); pa.closeSubpath()
                })
                // Copa hecha de tres círculos, con frutos recortados.
                var crown = Path()
                crown.addEllipse(in: CGRect(origin: p(18, 18), size: CGSize(width: 36 * w, height: 34 * w)))
                crown.addEllipse(in: CGRect(origin: p(46, 18), size: CGSize(width: 36 * w, height: 34 * w)))
                crown.addEllipse(in: CGRect(origin: p(30, 6), size: CGSize(width: 40 * w, height: 36 * w)))
                fill(crown)
                ctx.blendMode = .destinationOut
                for c in [p(34, 32), p(62, 28), p(50, 42)] {
                    fill(Path(ellipseIn: CGRect(x: c.x - 6 * w, y: c.y - 6 * w, width: 12 * w, height: 12 * w)))
                }
                ctx.blendMode = .normal
                for c in [p(34, 32), p(62, 28), p(50, 42)] {
                    fill(Path(ellipseIn: CGRect(x: c.x - 3.5 * w, y: c.y - 3.5 * w, width: 7 * w, height: 7 * w)))
                }
            default: // semilla: una semilla grande posada en la tierra, con un brote.
                fill(Path(ellipseIn: CGRect(origin: p(34, 44), size: CGSize(width: 32 * w, height: 22 * w))))
                stroke(Path { pa in pa.move(to: p(52, 46)); pa.addQuadCurve(to: p(58, 28), control: p(52, 34)) }, thin)
                fill(leaf(from: p(58, 28), to: p(74, 20), bulge: 0.35))
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        ForEach(Levels.order, id: \.self) { l in
            GrowthGlyph(level: l).frame(width: 80, height: 80).background(LevelStyle.fill(l), in: .rect(cornerRadius: 16))
        }
    }
}
