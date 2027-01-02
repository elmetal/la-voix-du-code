//
//  Tags.swift
//  LaVoixDuCode
//  
//  Created by elmetal on 2025/11/11
//  
//

import Foundation
import Ignite

/// Lists every tag with the number of its articles.
struct Tags: StaticPage {
    @Environment(\.articles) private var articles
    @Environment(\.site) private var site

    var title = "タグの一覧"
    var description = "記事に付いたタグの一覧です。"
    var path = "tags"

    var body: some HTML {
        Text("Tags")
            .font(.title1)

        List {
            ForEach(TagCount.counting(articles.all.compactMap(\.tags))) { tag in
                ListItem {
                    Link(tag.name, target: site.sitePath(tagPath(tag.name)))
                    Span("\(tag.count)件")
                        .class("text-body-secondary", "ms-2")
                }
                .class("py-2")
            }
        }
        .class("list-unstyled")
    }
}

/// Lists the articles with a tag.
///
/// This is a `StaticPage` because the path of a `TagPage` can't be customized.
struct TaggedPosts: StaticPage {
    @Environment(\.articles) private var articles

    let tag: String

    var title: String { "\(tag)の記事" }
    var description: String { "\(tag)タグの付いた記事の一覧です。" }
    var path: String { tagPath(tag) }

    var body: some HTML {
        Text(tag)
            .font(.title1)

        PostList(articles: articles.tagged(tag))
    }
}
