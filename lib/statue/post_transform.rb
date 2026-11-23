module Statue
  class PostTransform < DOMTransform
    def transform(post)
      at('h1 a', post.title, href: post.uri)

      at(:header) do
        at('.main-image') { transform_main_image(post.main_image) }
        clone_each('a.tag', post.tags, separator: ', ') do |tag|
          text!(tag.human_name)
          attrs!({href: tag.uri})
        end
        at('.bleet') { remove! unless post.bleet? }
      end

      at('.post-date', post.human_date)
      at_each('a.post-github', href: post.github_url)
      at('.post-content') { html!(post.html) }

      at('.original-publication') do
        if (note = post.original_publication_note)
          text!(note)
        else
          remove!
        end
      end

      at('#post-comments') do
        if post.draft? || post.disqus_id.nil?
          remove!
        else
          at('#disqus_script') do
            interpolate_text!({
              'disqus-id' => JSON.dump(post.disqus_id),
              'disqus-title' => JSON.dump(post.title),
              'disqus-url' => JSON.dump(post.url),
            })
          end
          unwrap!
        end
      end
    end

    private

      def transform_main_image(main_image)
        unless main_image&.show?
          remove!
          return
        end

        at(:img, src: main_image.uri)

        at('.credit') do
          if main_image.artist
            at('a.artist', main_image.artist.name, href: main_image.artist.url)
          else
            remove!
          end
        end
      end
  end
end
