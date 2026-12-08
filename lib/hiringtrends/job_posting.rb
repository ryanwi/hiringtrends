# frozen_string_literal: true

module HiringTrends
  # Represents a job posting from an HN comment that can be searched against
  class JobPosting
    attr_reader :original_text, :text

    def initialize(job_description:, posted_at: nil)
      @posted_at = posted_at
      @original_text = job_description
      @visible_text = TermDiscovery::Parser.clean_text(job_description)
      @text = @visible_text.downcase
    end

    def term?(term)
      modifier = TermsDictionary.parse_modifier(term)

      return term?(term.split("/").first) || term_with_modifier?(modifier) if modifier

      search_term = term.downcase
      return text.gsub(%r{https?://\S+}i, " ").match?(/(?<![\w.@])ai(?!\w)/) if search_term == "ai"
      return model_term?(search_term) if %w[grok llama].include?(search_term)
      return true if term_in_text?(search_term)
      return true if term_special_cases?(search_term)

      false
    end

    private

    attr_writer :original_text, :text

    # Naive tokenization of comment, build the terms contained in the comment and lower case for searching
    # For multi-word phrases (e.g. Visual Basic), search directly against the comment string.
    def words
      @words ||= text.split(/[[:space:]!|\\;:,.?\/'()\[\]]/).map(&:strip).reject(&:empty?).map(&:downcase)
    end

    def original_words
      @original_words ||= @visible_text.split(/[[:space:]!|\\;:,.?\/'()\[\]]/)
    end

    def term_in_text?(term)
      if term.include?(" ") || term.include?(".")
        # For multi-word phrases (e.g. Visual Basic), search directly against the comment string.
        return true if text.include?(term)
      elsif words.include?(term)
        return true
      end

      false
    end

    def model_term?(term)
      return grok_model? if term == "grok"

      llama_model?
    end

    def grok_model?
      # Older posts use Grok as a company or framework name, before xAI announced its model.
      return false if @posted_at && @posted_at < "2023-11-03"

      @visible_text.match?(/\bGrok\b/) || text.match?(/\bgrok(?:\.com\b|[- ]\d)/)
    end

    def llama_model?
      return false if @posted_at && @posted_at < "2023-02-24"

      @visible_text.match?(/\bLlama(?:\s*[- ]?\d+|\b)/i)
    end

    def term_special_cases?(term)
      return true if term == "golang" && original_words.include?("Go")

      false
    end

    def term_with_modifier?(modifier)
      modifier_data = modifier.match(/\[(.*?)\]/).captures.first

      if modifier.start_with?("js[")
        search_js_variations(modifier_data)
      elsif modifier.start_with?("alias[")
        search_alias_variations(modifier_data)
      else
        false
      end
    end

    def search_js_variations(data)
      [data, "#{data}.js", "#{data}js"].any? { |variation| term?(variation) }
    end

    def search_alias_variations(data)
      data.split("|").any? { |a| term?(a) }
    end
  end
end
