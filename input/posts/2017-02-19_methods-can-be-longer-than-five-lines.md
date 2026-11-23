{:title "Methods Can Be Longer Than Five Lines"
 :tags [:ruby-pigeon :ruby]
 :originally-published-on :ruby-pigeon}

So you've decided to apply [Sandi Metz's Rules For Developers][smrfd], including:

> Rule #2: Methods can be no longer than five lines of code.

This rule sounds simple in theory, but you will discover difficulties when applying it strictly.

Let's look at the pros and cons of short methods, and when it's OK to break the rule.


<!--more-->

The Good
--------

Short methods are usually easier to read and understand.

 1. Small, well-named methods result in _self-documenting code_.
    Method names are a kind of documentation – they describe what a chunk of code does.
    Since every method is small, you will need to write more methods, which means more names.

 2. Small methods have lower [cyclomatic complexity][] – fewer loops, branches, early returns, etc.

 3. Small methods have fewer local variables, and it's easier to see where all the variables are used.

I have some – let's call them "interesting" – stories about that particular codebase.
{:.aside}

Before we get into the bad stuff, I want to make it clear that short methods are a good thing, in general.
I have worked with functions that are many hundreds of lines long, with dozens of mutable local variables, and return statements everywhere.
Simple questions like _"what's in this local variable?"_ and _"will this line of code run?"_ were very difficult to answer.
Let me assure you that long functions can be a special kind of nightmare.


The Bad
-------

As always, there are trade-offs.

 1. Short methods require _more code_ – more methods, more classes, more lines of code in total.
    Code contains bugs, takes time to read/understand, takes time to execute, and takes time to write – all things we want to minimise.
    As a general rule, when two different implementations achieve the same result, the one with less code is superior.
    No code is better than no code.

 2. Extracting code into separate methods creates _indirection_.
    Functionality is spread across multiple methods, possibly in different classes.
    Instead of reading just one method, you may need to read four methods, and understand how they all interact with each other.

Sometimes, even though each individual method becomes simpler, the overall complexity _increases_.
Small methods do not destroy complexity, they push it up into the class or the system.


It's Just A Guideline
---------------------

The number five is arbitrary.
Well-written methods do not magically turn into spaghetti if you add a sixth line.

The "five lines" rule is intended as a guideline or a suggestion, not a law.
It's a good default, and it's catchy, but it's also an oversimplification.

On [Bike Shed LIVE!](https://www.youtube.com/watch?v=3DEA8njVTIc) at RailsConf 2016, Sandi said this:

[Cargo cult programming][] is programming using rituals that serve no real purpose.
It usually happens when one programmer copies the behaviour of another programmer, without understanding the reasoning.
{:.aside}

> I was helping a company in San Fransisco, doing a little consoluting gig.
> They had the classic "many things too big" problem – "many things too connected" problem.
> They had a lot of 5,000 line ActiveRecord models.
> And so, a lot of controllers that knew everything, a lot of views that needed 20 or 30 instance variables.
> [...]
> So I made those rules up as an antidote for a very specific, bad situation.
>
> And then I went on the Ruby Rogues and [...] I repeated them, on the air, in public, and that was like a bomb went off.
>
> There are actually six rules, and the sixth rule is that you can break any of the first five, as long as you can get your pair to agree.
> Why is it that we're such cargo culters about it? It's like, that's the rule that people forget.
>
> &mdash; Sandi Metz
> {:.author}


When To Break The Rule
----------------------

Here are three questions you can ask when you're considering breaking the rule:

 1. **Would a method name make the code more clear?**
    A good method name can make code more readable, but a bad method can make the code worse.
    For example, `x % 5 == 0` could be written more clearly as `x.divisible_by?(5)`.

 2. **Would multiple smaller methods be easier to understand?**
    The larger a method becomes, the more confusing it gets.
    Decomposing a large method into simpler parts often makes the whole thing easier to understand –
    but not always.

 3. **Would the smaller methods be simple?**
    Each smaller method should be obviously simpler than the large method –
    fewer arguments, fewer local variables, fewer loops and branches.
    If all the small methods are complicated too, then you're not going to see any benefit.

If you can answer "yes" to all three questions, then go ahead with the refactoring.
If all the answers are "no", keep the long method the way that it already is.
If the answers are mixed, then go with your intuition.


An Example
----------

This article was inspired by a [question on reddit](https://np.reddit.com/r/ruby/comments/5nvhil/struggling_with_sandi_metzs_no_methods_longer/).
Someone asked how to get the following method to be under five lines:

```ruby
def bin_search(array, target)
  min = 0
  max = array.length - 1
  while min <= max
    guess = (min + max) / 2
    case array[guess] <=> target
    when -1 then min = guess + 1
    when 0  then return guess
    when 1  then max = guess - 1
    end
  end

  -1
end
```

Another person suggested this refactoring:

```ruby
def bin_search(array, target)
  scope, guess = initial_guess(array)
  until search_complete(array, guess, target) do
    scope, guess = improve_guess(scope, guess)
  end
  search_result(array, guess, target)
end
```

Let me start by saying that this refactoring is a good demonstration of _how_ to break down a large method into smaller ones.
It shows how to pick chunks of code, and extract them into new methods, in a sensible way.

However, I'm going to argue here that the original method should not be broken down, because it makes the code worse.
Referring to the questions above:

 1. Do the four new method names `initial_guess`, `search_complete`, `search_result`, and `improve_guess` make the code more clear?
    I say no.
    This is an implementation of the [binary search algorithm][], and the algorithm does not include any of those names.
    I can't even see the algorithm anymore, because these new methods are hiding the implementation.
    The new names make the implementation less clear than the original, in my opinion.

 2. Are five smaller methods easier to understand than one big method?
    Again, I say no.
    Spreading the algorithm across five methods has made it more difficult to understand, as a whole.
    And to complicate things further, they introduce a new "scope" concept, which didn't exist in the original implementation, and doesn't exist in the binary search algorithm either.

 3. Are the four new methods simple?
    I don't think so.
    Three of the four new methods take _more_ arguments than the original method.
    All the new methods are tightly coupled together, with shared arguments and return values.
    They are not independant or reusable.

Personally, I would actually make some minor changes to the original method, but those changes aren't relevant to the topic of this article.
{:.aside}

In my opinion, this refactoring is making the code worse.
Turning an 11 line method into five separate methods is just creating more code with no benefit.
The original method is good enough.


[smrfd]: https://robots.thoughtbot.com/sandi-metz-rules-for-developers
[cyclomatic complexity]: https://en.wikipedia.org/wiki/Cyclomatic_complexity
[binary search algorithm]: https://en.wikipedia.org/wiki/Binary_search_algorithm
[Cargo cult programming]: https://en.wikipedia.org/wiki/Cargo_cult_programming
