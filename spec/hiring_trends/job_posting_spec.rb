# frozen_string_literal: true

describe HiringTrends::JobPosting do
  describe "#term?" do
    it "finds a basic term" do
      comment = described_class.new(job_description: "Javascript visual basic web services")
      expect(comment.term?("Javascript")).to be true
    end

    it "counts multi-word terms" do
      comment = described_class.new(job_description: "Javascript visual basic web services")
      expect(comment.term?("Visual Basic")).to be true
    end

    it "separates words with slash separators" do
      comment = described_class.new(job_description: "in this comment is ruby/javascript")
      expect(comment.term?("Ruby")).to be true
    end

    it "separates words with comma separators" do
      comment = described_class.new(job_description: "in this comment is ruby, javascript.")
      expect(comment.term?("Ruby")).to be true
    end

    it "separates words with periods at end of sentence" do
      comment = described_class.new(job_description: "This comment has ruby.")
      expect(comment.term?("Ruby")).to be true
    end

    it "is case insensitive" do
      comment = described_class.new(job_description: "This comment has ruby in it")
      expect(comment.term?("Ruby")).to be true
    end

    it "ignore quotes" do
      comment = described_class.new(job_description: "Javascript  ['angular','backbone','node']")
      expect(comment.term?("angular")).to be true
    end

    it "counts Objective-c" do
      comment = described_class.new(job_description: "Primary languages are javascript and python, with a history in php and a little bit of Objective-c. I have experience with many of the common client-side frameworks like Backbone, Knockout, etc.")
      expect(comment.term?("Objective-c")).to be true
    end

    it "counts .NET" do
      comment = described_class.new(job_description: "this comment has .NET in it")
      expect(comment.term?(".NET")).to be true
    end

    it "counts ASP.NET" do
      comment = described_class.new(job_description: "this comment has ASP.NET in it")
      expect(comment.term?("ASP.NET")).to be true
    end

    it "counts term with javascript modifier and dot notation" do
      comment = described_class.new(job_description: "includes node.js, mongodb")
      expect(comment.term?("node.js/js[node]")).to be true
    end

    it "counts term with javascript modifier and no dot" do
      comment = described_class.new(job_description: "includes NodeJS, mongodb")
      expect(comment.term?("node.js/js[node]")).to be true
    end

    it "counts term with javascript modifier and no dot or extension" do
      comment = described_class.new(job_description: "includes Node, mongodb")
      expect(comment.term?("node.js/js[node]")).to be true
    end

    it "counts term with alias modifier using first alias" do
      comment = described_class.new(job_description: "includes mongo and node")
      expect(comment.term?("Mongodb/alias[mongo|mongodb]")).to be true
    end

    it "counts term with alias modifier using 2nd alias" do
      comment = described_class.new(job_description: "includes mongodb and node")
      expect(comment.term?("Mongodb/alias[mongo|mongodb]")).to be true
    end

    it "doesn't count term when it uses alias modifer and none of the aliases are found" do
      comment = described_class.new(job_description: "includes ruby, rails, postgres")
      expect(comment.term?("Mongodb/alias[mongo|mongodb]")).to be false
    end

    it "counts the term's own name when it has an alias modifier that doesn't list it" do
      comment = described_class.new(job_description: "We use Next.js and React")
      expect(comment.term?("Next.js/alias[NextJS]")).to be true
    end

    it "matches AI in visible compounds and encoded pairs" do
      ["AI-powered", "AI&#x2F;ML", "<p>AI</p>"].each do |description|
        expect(described_class.new(job_description: description).term?("AI")).to be true
      end
    end

    it "ignores AI inside names, domains and link destinations" do
      description = 'OpenAI | example.ai | <a href="https://example.org/ai-jobs">Apply</a>'
      expect(described_class.new(job_description: description).term?("AI")).to be false
    end

    it "matches names separated by an HTML-encoded slash" do
      comment = described_class.new(job_description: "<p>Claude&#x2F;OpenAI and SRE&#x2F;SWE")
      expect(comment.term?("Claude")).to be true
      expect(comment.term?("SRE")).to be true
    end

    it "distinguishes the Grok model from older names and the verb" do
      expect(described_class.new(job_description: "Grok APIs", posted_at: "2014-08-01").term?("Grok")).to be false
      expect(described_class.new(job_description: "We grok distributed systems").term?("Grok")).to be false
      ["Cursor/Grok", "grok-2", "grok.com"].each do |description|
        expect(described_class.new(job_description: description).term?("Grok")).to be true
      end
    end

    it "distinguishes Meta's Llama models from older names" do
      expect(described_class.new(job_description: "Fat Llama", posted_at: "2019-04-01").term?("Llama")).to be false
      expect(described_class.new(job_description: "Serving Llama 3", posted_at: "2026-12-01").term?("Llama")).to be true
    end

    context "when term is golang" do
      it "counts capital G Go for golang with trailing comma" do
        comment = described_class.new(job_description: "Stack: Go, TypeScript, GraphQL, Docker + Kubernetes")
        expect(comment.term?("golang")).to be true
      end

      it "counts capital G Go for golang after paren" do
        comment = described_class.new(job_description: "Apple | Backend (Go, PostgreSQL) engineer | Shanghai, China | ONSITE | Full Time")
        expect(comment.term?("golang")).to be true
      end

      it "counts capital G Go for golang on its own" do
        comment = described_class.new(job_description: "the frontend app is Go in the back and react/redux in the front")
        expect(comment.term?("golang")).to be true
      end

      it "counts capital G Go for golang near slash" do
        comment = described_class.new(job_description: "Nyaruka Ltd - Senior SDE - Go / Python / React / Postgres - REMOTE - $90-$150k")
        expect(comment.term?("golang")).to be true
      end

      it "counts capital G Go for golang after slash" do
        comment = described_class.new(job_description: "We're looking for a C++/Go hacker")
        expect(comment.term?("golang")).to be true
      end
    end
  end
end
