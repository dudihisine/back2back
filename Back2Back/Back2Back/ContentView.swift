import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "keyboard")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Back2Back")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Keyboard Layout Converter")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Divider()
                .padding(.vertical)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("How to use:")
                    .font(.headline)
                
                HStack(alignment: .top) {
                    Text("1.")
                    Text("Select text that was typed in the wrong keyboard layout")
                }
                
                HStack(alignment: .top) {
                    Text("2.")
                    Text("Press ⌘⇧L (Command + Shift + L)")
                }
                
                HStack(alignment: .top) {
                    Text("3.")
                    Text("The text will be converted to the correct layout")
                }
            }
            .padding()
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(10)
            
            Text("Works with any keyboard layouts configured on your Mac!")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
        .frame(width: 400)
    }
}

#Preview {
    ContentView()
}
