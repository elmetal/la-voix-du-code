//
//  Tags.swift
//  LaVoixDuCode
//  
//  Created by elmetal on 2025/11/11
//  
//

import Foundation
import Ignite

/// Lists the articles with a tag, or every article if `tag` is nil.
///
/// This is a `StaticPage` because the path of a `TagPage` can't be customized.
struct Tags: StaticPage {
    @Environment(\.articles) private var articles
    @Environment(\.site) private var site

    let tag: String?

    var title: String { tag.map { "\($0)の記事" } ?? "すべての記事" }
    var description: String {
        tag.map { "\($0)タグの付いた記事の一覧です。" } ?? "すべての記事の一覧です。"
    }
    var path: String { tag.map(tagPath) ?? "tags" }

    private var taggedArticles: [Article] {
        tag.map(articles.tagged) ?? articles.all
    }

    var body: some HTML {
        Text(tag ?? "All posts")
            .font(.title1)

        Section {
            VStack(alignment: .leading) {
                ForEach(taggedArticles) { article in
                    HStack {
                        Text(article.formattedDate)
                            .class("font-monospace")
                        Text {
                            Link(article.title, target: site.sitePath(article.path))
                        }
                    }
                }
            }
        }
    }
}
