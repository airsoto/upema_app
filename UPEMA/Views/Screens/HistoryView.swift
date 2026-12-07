import SwiftUI

struct HistoryView: View {
    var showsNavigationTitle = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Image("HistoryHero")
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .accessibilityLabel("José Luis Moro y Mario Gil, integrantes de Un Pingüino En Mi Ascensor")
                Text("Desde Madrid, 1985").font(.largeTitle.bold())
                Text("Un Pingüino en mi Ascensor (UPEMA) es un grupo español de pop electrónico e irreverente formado en Madrid en 1985 por José Luis Moro, al que pronto se unió Mario Gil como productor y segundo integrante del dúo.")
                    .font(.title3).lineSpacing(7)
                Divider()
                Link(destination: URL(string: "https://en.wikipedia.org/wiki/Un_Ping%C3%BCino_en_mi_Ascensor")!) {
                    Label("Leer más en Wikipedia", systemImage: "arrow.up.right.square")
                }
                Divider()
                VStack(alignment: .leading, spacing: 10) {
                    Text("Desarrollado por: Angel Soto.")
                    Text("Con autorización de Un Pingüino En Mi Ascensor (Jose Luis Moro & Mario Gil).")
                    Text("Todos los derechos de la aplicación y de su contenido pertenecen a Un Pingüino En Mi Ascensor. Yo sólo me he divertido haciéndola.")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineSpacing(3)
            }.padding()
        }
        .background(Color.black)
        .navigationTitle(showsNavigationTitle ? "El grupo" : "")
    }
}
