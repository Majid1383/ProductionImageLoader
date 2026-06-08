//
//  FeedView.swift
//  ProductionImageLoader
//
//  Created by Abdul Majid Shaikh on 08/06/26.
//

import SwiftUI

struct FeedView: View {
    
    // A generator of high-res image URLs to simulate a heavy feed
    let sampleURLs: [URL] = (1...150).compactMap {
        URL(string: "https://picsum.photos/id/\($0)/3000/2000")
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(sampleURLs, id: \.self) { url in
                        VStack(alignment: .leading) {
                            HStack {
                                
                                Image(systemName: "person.fill")
                                    .frame(width: 50, height: 50)
                                    .cornerRadius(40)
                                
                                Text("Sample Feed")
                                    .font(.headline)
                            }
                            .padding(.horizontal)
                            
                            // Using our high-performance custom image loader
                            AsyncCachedImage(url: url, targetSize: CGSize(width: 380, height: 480))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            
                            Text("This high-res image was downsampled directly on a background thread using modern Swift Concurrency.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationTitle("Production Feed")
        }
    }
}

#Preview {
    FeedView()
}
